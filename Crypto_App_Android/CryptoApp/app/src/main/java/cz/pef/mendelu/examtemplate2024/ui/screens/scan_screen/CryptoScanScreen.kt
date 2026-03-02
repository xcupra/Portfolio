package cz.pef.mendelu.examtemplate2024.ui.screens.scan_screen

import android.util.Log
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView

import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.LocalLifecycleOwner
import cz.pef.mendelu.examtemplate2024.analyzer.CryptoTextRecognizer
import cz.pef.mendelu.examtemplate2024.navigation.INavigationRouter
import cz.pef.mendelu.examtemplate2024.ui.elements.BaseScreen

import kotlinx.coroutines.coroutineScope


import android.Manifest
import android.content.pm.PackageManager
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.*
import androidx.core.content.ContextCompat
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.ui.platform.LocalContext

@Composable
fun CryptoScanScreen(navigation: INavigationRouter) {
    val context = LocalContext.current

    // Stav pre sledovanie povolenia kamery
    var hasCameraPermission by remember { mutableStateOf(false) }
    var isPermissionChecked by remember { mutableStateOf(false) }

    // Launcher pre žiadosť o povolenie
    val permissionLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.RequestPermission()
    ) { isGranted ->
        hasCameraPermission = isGranted
        isPermissionChecked = true
    }

    // Požiadanie o povolenie, ak ešte nebolo udelené
    LaunchedEffect(Unit) {
        if (ContextCompat.checkSelfPermission(context, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
            hasCameraPermission = true
            isPermissionChecked = true
        } else {
            permissionLauncher.launch(Manifest.permission.CAMERA)
        }
    }

    when {
        !isPermissionChecked -> {
            // Zobrazíme loading indikátor počas kontroly povolenia
            LoadingScreen()
        }
        hasCameraPermission -> {
            // Ak má používateľ povolenie, zobrazíme kameru
            CameraScreen(navigation)
        }
        else -> {
            // Ak používateľ odmietne povolenie, zobrazíme upozornenie
            PermissionDeniedScreen()
        }
    }
}

@Composable
fun LoadingScreen() {
    Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
        CircularProgressIndicator(color = MaterialTheme.colorScheme.primary)
    }
}

@Composable
fun PermissionDeniedScreen() {
    Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
        Text(
            text = "Camera permission is required to scan cryptocurrencies.",
            color = MaterialTheme.colorScheme.error,
            modifier = Modifier.padding(16.dp)
        )
    }
}
@Composable
fun CameraScreen(navigation: INavigationRouter) {
    val viewModel = hiltViewModel<CryptoScanViewModel>()
    val uiState by viewModel.uiState.collectAsState()

    val textRecognizer = remember {
        CryptoTextRecognizer { cryptoName ->
            viewModel.onCryptoDetected(cryptoName)
        }
    }

    DisposableEffect(Unit) {
        onDispose { viewModel.resetState() }
    }

    LaunchedEffect(uiState) {
        if (uiState is CryptoScanState.Success) {
            navigation.navigateToFavoriteCryptoDetailScreen()
        }
    }

    BaseScreen(
        topBarText = "Scan Cryptocurrency",
        onBackClick = {
            viewModel.resetState()
            navigation.returnBack()
        }
    ) { paddingValues ->
        CameraComposeView(
            paddingValues = paddingValues,
            analyzer = textRecognizer,
            uiState = uiState
        )
    }
}



@Composable
fun CameraComposeView(
    paddingValues: PaddingValues,
    analyzer: ImageAnalysis.Analyzer,
    uiState: CryptoScanState,
    modifier: Modifier = Modifier
) {
    val context = LocalContext.current
    val lifecycleOwner = LocalLifecycleOwner.current

    val cameraProviderFuture = remember { ProcessCameraProvider.getInstance(context) }

    val previewView = remember {
        PreviewView(context).apply {
            implementationMode = PreviewView.ImplementationMode.PERFORMANCE
        }
    }

    DisposableEffect(previewView) {
        val cameraProvider = cameraProviderFuture.get()
        try {
            cameraProvider.unbindAll()
            val preview = Preview.Builder().build().apply {
                setSurfaceProvider(previewView.surfaceProvider)
            }
            val imageAnalysis = ImageAnalysis.Builder()
                .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                .build().apply {
                    setAnalyzer(ContextCompat.getMainExecutor(context), analyzer)
                }

            cameraProvider.bindToLifecycle(
                lifecycleOwner,
                CameraSelector.DEFAULT_BACK_CAMERA,
                preview,
                imageAnalysis
            )
        } catch (e: Exception) {
            Log.e("CameraComposeView", "Camera initialization failed", e)
        }

        onDispose { cameraProvider.unbindAll() }
    }

    Box(
        modifier = modifier.fillMaxSize().padding(paddingValues),
        contentAlignment = Alignment.Center
    ) {
        AndroidView(factory = { previewView }, modifier = Modifier.fillMaxSize())

        if (uiState is CryptoScanState.Loading) {
            CircularProgressIndicator(modifier = Modifier.align(Alignment.Center))
        } else if (uiState is CryptoScanState.Error) {
            Text(
                text = (uiState as CryptoScanState.Error).message,
                color = MaterialTheme.colorScheme.error,
                modifier = Modifier.align(Alignment.Center).padding(16.dp)
            )
        }
    }
}







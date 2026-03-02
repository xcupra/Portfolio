package cz.pef.mendelu.examtemplate2024.analyzer

import androidx.camera.core.ExperimentalGetImage
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions

class CryptoTextRecognizer(
    private val onCryptoDetected: (String) -> Unit
) : ImageAnalysis.Analyzer {
    private val textRecognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)

    @androidx.annotation.OptIn(ExperimentalGetImage::class)
    override fun analyze(imageProxy: ImageProxy) {
        val mediaImage = imageProxy.image
        if (mediaImage != null) {
            val image = InputImage.fromMediaImage(mediaImage, imageProxy.imageInfo.rotationDegrees)

            textRecognizer.process(image)
                .addOnSuccessListener { visionText ->
                    val detectedText = visionText.text.lowercase()

                    // Optimalizovaný zoznam kryptomien
                    val cryptoNames = listOf(
                        "bitcoin", "ethereum", "tether",
                        "ripple", "binancecoin",
                        "solana", "dogecoin", "usd-coin",
                        "cardano", "staked-ether", "tron",
                        "avalanche-2", "sui", "wrapped-steth",
                        "the-open-network", "chainlink", "shiba-inu",
                        "wrapped-bitcoin", "stellar", "hedera-hashgraph",
                        "polkadot", "weth", "bitcoin-cash","leo-token",
                        "uniswap", "pepe", "litecoin", "bitget-token",
                        "hyperliquid", "wrapped-eeth", "near", "ethena-usde",
                        "usds", "aptos", "internet-computer", "aave",
                        "mantle", "dai", "filecoin", "ethena", "algorand",
                        "okb", "kaspa", "cosmos", "optimism", "blockstack",
                        "celestia", "pudgy-penguins", "bonk",
                        "injective-protocol", "theta-token",
                        "virtual-protocol", "monero", "arbitrum",
                        "dai", "filecoin", "ethena", "algorand", "okb",
                        "kaspa", "cosmos", "optimism", "blockstack",
                        "celestia", "pudgy-penguins", "bonk",
                        "injective-protocol", "theta-token", "immutable-x",
                        "movement", "gatechain-token", "sonic-3",
                        "the-graph", "ai16z", "coinbase-wrapped-btc",
                        "worldcoin-wld", "binance-peg-weth", "ondo-finance",
                        "fantom", "first-digital-usd", "usual-usd", "dogwifcoin",
                        "sei-network", "floki", "rocket-pool-eth",
                        "kelp-dao-restaked-eth", "jasmycoin", "lido-dao",
                        "gala", "lombard-staked-btc", "raydium", "quant-network",
                        "fasttoken", "mantle-staked-ether", "the-sandbox",
                        "thorchain", "jupiter-exchange-solana", "flare-networks",
                        "binance-staked-sol", "tezos", "maker", "xdce-crowd-sale",
                        "based-brett", "beam-2", "solv-btc"
                    )

                    // Presná detekcia pomocou regulárnych výrazov
                    cryptoNames.find { crypto ->
                        Regex("\\b$crypto\\b").containsMatchIn(detectedText)
                    }?.let { cryptoName ->
                        onCryptoDetected(cryptoName)
                    }
                }
                .addOnFailureListener {
                    // Logovanie chyby pre debugging
                    it.printStackTrace()
                }
                .addOnCompleteListener {
                    imageProxy.close()
                }
        } else {
            imageProxy.close()
        }
    }
}

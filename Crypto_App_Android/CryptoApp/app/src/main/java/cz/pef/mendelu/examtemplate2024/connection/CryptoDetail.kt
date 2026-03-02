package cz.pef.mendelu.examtemplate2024.connection

data class CryptoDetail(
    val id: String? = null,
    val symbol: String? = null,
    val name: String? = null,
    val web_slug: String? = null,
    val hashing_algorithm: String? = null,
    val categories: List<String>? = null,
    val description: Description? = null,
    val links: Links? = null,
    val block_time_in_minutes: Int? = null,
    val image: Images? = null
)

data class Description(
    val en: String? = null
)

data class Links(
    val homepage: List<String>? = null,
    val blockchain_site: List<String>? = null,
    val official_forum_url: List<String>? = null,
    val whitepaper: String? = null
)

data class Images(
    val thumb: String? = null,
    val small: String? = null,
    val large: String? = null
)
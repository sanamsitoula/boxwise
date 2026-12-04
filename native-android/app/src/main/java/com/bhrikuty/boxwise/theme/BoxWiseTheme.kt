package com.bhrikuty.boxwise.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

object BoxColors {
    val Teal = Color(0xFF114B5F)
    val TealDark = Color(0xFF0A3543)
    val Navy = Color(0xFF0A2342)
    val Amber = Color(0xFFE8A33D)
    val AmberDark = Color(0xFFC9821E)
    val OffWhite = Color(0xFFFAF6EE)
    val Card = Color(0xFFFFFFFF)
    val SurfaceLow = Color(0xFFF4EFE4)
    val SurfaceContainer = Color(0xFFEFE9DC)
    val Ink = Color(0xFF1F2A33)
    val Muted = Color(0xFF6B7785)
    val Hairline = Color(0xFFE2DDD2)
    val Danger = Color(0xFFB23A2E)
    val Success = Color(0xFF3E7C5B)
}

private val BoxWiseLightScheme = lightColorScheme(
    primary = BoxColors.Teal,
    onPrimary = Color.White,
    primaryContainer = Color(0xFFCBE6EC),
    onPrimaryContainer = BoxColors.TealDark,
    secondary = BoxColors.Amber,
    onSecondary = Color(0xFF3A2A0A),
    secondaryContainer = Color(0xFFFBE3BE),
    onSecondaryContainer = BoxColors.AmberDark,
    tertiary = BoxColors.Navy,
    onTertiary = Color.White,
    error = BoxColors.Danger,
    onError = Color.White,
    background = BoxColors.OffWhite,
    onBackground = BoxColors.Ink,
    surface = BoxColors.Card,
    onSurface = BoxColors.Ink,
    surfaceVariant = BoxColors.SurfaceContainer,
    onSurfaceVariant = BoxColors.Muted,
    outline = BoxColors.Hairline
)

@Composable
fun BoxWiseTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = BoxWiseLightScheme,
        content = content
    )
}

package com.abybijo.agent0.ui.components

import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.graphics.graphicsLayer

/**
 * Clickable with no Material ripple. Agent-0 never uses ripples —
 * feedback is carried by a subtle press scale (v2.1.0: previously
 * only Primary/Ghost buttons scaled, so card taps felt silent),
 * inversion and haptics, which keeps the monochrome surface clean.
 */
fun Modifier.noRippleClickable(
    enabled: Boolean = true,
    interactionSource: MutableInteractionSource? = null,
    onClick: () -> Unit
): Modifier = composed {
    val source = interactionSource ?: remember { MutableInteractionSource() }
    val pressed by source.collectIsPressedAsState()
    this
        .graphicsLayer {
            val scale = if (pressed && enabled) 0.99f else 1f
            scaleX = scale
            scaleY = scale
        }
        .clickable(
            interactionSource = source,
            indication = null,
            enabled = enabled,
            onClick = onClick
        )
}

/** Convenience for a composable-scoped interaction source. */
@Composable
fun rememberInteraction(): MutableInteractionSource = remember { MutableInteractionSource() }

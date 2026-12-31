package com.abybijo.agent0.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.clipPath
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.abybijo.agent0.ui.theme.Ink

/**
 * Origami avatars (v2.1.0): twelve paper-folded animals drawn in
 * code on a Compose Canvas from polygon data. Inbuilt only — no
 * image assets, no upload, no network, no new permissions.
 * Coordinates live in a 100x100 design space and scale to the
 * fixed slot size, so text scale can never distort or shift them.
 */
enum class AvatarShapeKind { POLY, CIRCLE, LINE }

class AvatarShape(
    val kind: AvatarShapeKind,
    val coords: FloatArray,
    val fill: Color,
    val strokeWidth: Float = 0f
)

class OrigamiAvatarDef(val id: String, val name: String, val shapes: List<AvatarShape>)

object OrigamiAvatars {
    const val DEFAULT_ID = "penguin"

    val all: List<OrigamiAvatarDef> = listOf(
        OrigamiAvatarDef("penguin", "Penguin", listOf(
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(24f, 50f, 13f, 69f, 27f, 71f), Color(0xFF2B2B2B)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(76f, 50f, 87f, 69f, 73f, 71f), Color(0xFF2B2B2B)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(50f, 13f, 71f, 28f, 76f, 60f, 64f, 86f, 36f, 86f, 24f, 60f, 29f, 28f), Color(0xFF3D3D3D)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(50f, 13f, 71f, 28f, 76f, 60f, 64f, 86f, 50f, 86f), Color(0xFF2B2B2B)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(50f, 36f, 63f, 47f, 61f, 71f, 50f, 83f, 39f, 71f, 37f, 47f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(37f, 47f, 50f, 36f, 50f, 83f, 39f, 71f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(41f, 31f, 2.5f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(59f, 31f, 2.5f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(45f, 37f, 55f, 37f, 50f, 45f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(37f, 86f, 46f, 86f, 41f, 92f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(54f, 86f, 63f, 86f, 59f, 92f), Color(0xFF7E7768)),
        )),
        OrigamiAvatarDef("fox", "Fox", listOf(
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(20f, 40f, 28f, 10f, 45f, 30f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(80f, 40f, 72f, 10f, 55f, 30f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(27f, 33f, 31f, 18f, 40f, 29f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(73f, 33f, 69f, 18f, 60f, 29f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(20f, 40f, 80f, 40f, 66f, 68f, 50f, 86f, 34f, 68f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(20f, 40f, 80f, 40f, 50f, 54f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(20f, 40f, 50f, 54f, 34f, 68f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(80f, 40f, 50f, 54f, 66f, 68f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(39f, 67f, 61f, 67f, 50f, 86f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(45f, 77f, 55f, 77f, 50f, 83f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(32f, 53f, 41f, 51f, 36f, 57f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(68f, 53f, 59f, 51f, 64f, 57f), Color(0xFF0A0A0A)),
        )),
        OrigamiAvatarDef("crane", "Crane", listOf(
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(30f, 60f, 12f, 32f, 36f, 52f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(34f, 58f, 50f, 16f, 50f, 58f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(50f, 16f, 66f, 58f, 50f, 58f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(28f, 60f, 50f, 50f, 72f, 60f, 50f, 74f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(50f, 50f, 72f, 60f, 50f, 74f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(64f, 56f, 79f, 27f, 86f, 31f, 71f, 59f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(79f, 27f, 94f, 33f, 81f, 36f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(80.5f, 30.5f, 1.7f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(42f, 74f, 46f, 74f, 44f, 82f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(54f, 74f, 58f, 74f, 56f, 82f), Color(0xFF7E7768)),
        )),
        OrigamiAvatarDef("owl", "Owl", listOf(
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(26f, 32f, 23f, 13f, 41f, 22f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(74f, 32f, 77f, 13f, 59f, 22f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(24f, 30f, 76f, 30f, 78f, 58f, 64f, 81f, 36f, 81f, 22f, 58f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(24f, 30f, 50f, 42f, 36f, 81f, 22f, 58f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(32f, 34f, 50f, 45f, 68f, 34f, 66f, 62f, 50f, 75f, 34f, 62f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(40f, 48f, 8.5f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(60f, 48f, 8.5f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(40f, 48f, 3.6f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(60f, 48f, 3.6f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(46f, 58f, 54f, 58f, 50f, 66f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(40f, 75f, 60f, 75f, 50f, 83f), Color(0xFFB0A894)),
        )),
        OrigamiAvatarDef("wolf", "Wolf", listOf(
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(24f, 37f, 30f, 13f, 44f, 28f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(76f, 37f, 70f, 13f, 56f, 28f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(29f, 31f, 32f, 19f, 40f, 28f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(71f, 31f, 68f, 19f, 60f, 28f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(24f, 37f, 76f, 37f, 78f, 56f, 64f, 74f, 50f, 88f, 36f, 74f, 22f, 56f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(24f, 37f, 76f, 37f, 50f, 51f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(22f, 56f, 40f, 58f, 36f, 74f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(78f, 56f, 60f, 58f, 64f, 74f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(40f, 68f, 60f, 68f, 50f, 88f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(44f, 78f, 56f, 78f, 50f, 85f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(33f, 50f, 42f, 48f, 37f, 54f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(67f, 50f, 58f, 48f, 63f, 54f), Color(0xFF0A0A0A)),
        )),
        OrigamiAvatarDef("cat", "Cat", listOf(
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(26f, 38f, 28f, 13f, 46f, 28f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(74f, 38f, 72f, 13f, 54f, 28f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(31f, 32f, 32f, 19f, 42f, 28f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(69f, 32f, 68f, 19f, 58f, 28f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(26f, 38f, 74f, 38f, 76f, 60f, 62f, 81f, 38f, 81f, 24f, 60f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(26f, 38f, 74f, 38f, 50f, 51f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(24f, 60f, 42f, 56f, 38f, 81f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(76f, 60f, 58f, 56f, 62f, 81f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(42f, 68f, 58f, 68f, 50f, 79f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(46f, 70f, 54f, 70f, 50f, 75f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(33f, 54f, 42f, 52f, 37.5f, 58.5f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(67f, 54f, 58f, 52f, 62.5f, 58.5f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.LINE, floatArrayOf(30f, 66f, 16f, 63f), Color(0xFF7E7768), 1.4f),
            AvatarShape(AvatarShapeKind.LINE, floatArrayOf(31f, 70f, 17f, 71f), Color(0xFF7E7768), 1.4f),
            AvatarShape(AvatarShapeKind.LINE, floatArrayOf(70f, 66f, 84f, 63f), Color(0xFF7E7768), 1.4f),
            AvatarShape(AvatarShapeKind.LINE, floatArrayOf(69f, 70f, 83f, 71f), Color(0xFF7E7768), 1.4f),
        )),
        OrigamiAvatarDef("bear", "Bear", listOf(
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(28f, 28f, 10.5f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(72f, 28f, 10.5f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(28f, 28f, 5f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(72f, 28f, 5f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(26f, 34f, 74f, 34f, 78f, 58f, 64f, 82f, 36f, 82f, 22f, 58f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(26f, 34f, 74f, 34f, 50f, 48f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(22f, 58f, 40f, 54f, 36f, 82f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(50f, 57f, 64f, 63f, 60f, 78f, 50f, 83f, 40f, 78f, 36f, 63f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(44f, 63f, 56f, 63f, 50f, 70f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.LINE, floatArrayOf(50f, 70f, 50f, 76f), Color(0xFF0A0A0A), 1.6f),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(38f, 50f, 2.9f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(62f, 50f, 2.9f), Color(0xFF0A0A0A)),
        )),
        OrigamiAvatarDef("rabbit", "Rabbit", listOf(
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(37f, 37f, 31f, 6f, 45f, 4f, 47f, 35f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(63f, 37f, 69f, 6f, 55f, 4f, 53f, 35f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(39f, 31f, 36f, 12f, 43f, 11f, 44f, 31f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(61f, 31f, 64f, 12f, 57f, 11f, 56f, 31f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(30f, 40f, 70f, 40f, 74f, 62f, 60f, 84f, 40f, 84f, 26f, 62f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(30f, 40f, 70f, 40f, 50f, 52f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(26f, 62f, 44f, 58f, 40f, 84f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(74f, 62f, 56f, 58f, 60f, 84f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(43f, 70f, 57f, 70f, 50f, 81f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(46f, 71f, 54f, 71f, 50f, 76f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(39f, 56f, 2.9f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(61f, 56f, 2.9f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(46.5f, 79f, 53.5f, 79f, 53.5f, 85f, 46.5f, 85f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.LINE, floatArrayOf(50f, 79f, 50f, 85f), Color(0xFF7E7768), 1.2f),
        )),
        OrigamiAvatarDef("deer", "Deer", listOf(
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(35f, 31f, 27f, 11f, 31f, 9f, 39f, 27f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(65f, 31f, 73f, 11f, 69f, 9f, 61f, 27f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(30f, 19f, 19f, 14f, 20f, 9f, 32f, 14f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(70f, 19f, 81f, 14f, 80f, 9f, 68f, 14f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(31f, 38f, 15f, 31f, 21f, 47f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(69f, 38f, 85f, 31f, 79f, 47f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(34f, 32f, 66f, 32f, 62f, 58f, 56f, 80f, 50f, 88f, 44f, 80f, 38f, 58f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(34f, 32f, 66f, 32f, 50f, 46f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(38f, 58f, 48f, 54f, 44f, 80f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(62f, 58f, 52f, 54f, 56f, 80f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(43f, 74f, 57f, 74f, 50f, 88f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(45f, 80f, 55f, 80f, 50f, 86f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(42f, 52f, 2.7f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(58f, 52f, 2.7f), Color(0xFF0A0A0A)),
        )),
        OrigamiAvatarDef("frog", "Frog", listOf(
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(34f, 33f, 9.5f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(66f, 33f, 9.5f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(22f, 44f, 78f, 44f, 80f, 64f, 64f, 82f, 36f, 82f, 20f, 64f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(22f, 44f, 78f, 44f, 50f, 57f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(20f, 64f, 40f, 60f, 36f, 82f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(80f, 64f, 60f, 60f, 64f, 82f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(34f, 31f, 3.8f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(66f, 31f, 3.8f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.LINE, floatArrayOf(34f, 67f, 42f, 72f, 50f, 73.5f, 58f, 72f, 66f, 67f), Color(0xFF7E7768), 1.8f),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(45f, 61f, 1.6f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(55f, 61f, 1.6f), Color(0xFF7E7768)),
        )),
        OrigamiAvatarDef("elephant", "Elephant", listOf(
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(31f, 29f, 11f, 39f, 15f, 67f, 33f, 71f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(69f, 29f, 89f, 39f, 85f, 67f, 67f, 71f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(29f, 37f, 18f, 44f, 21f, 62f, 32f, 64f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(71f, 37f, 82f, 44f, 79f, 62f, 68f, 64f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(32f, 25f, 68f, 25f, 70f, 52f, 62f, 74f, 38f, 74f, 30f, 52f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(32f, 25f, 68f, 25f, 50f, 40f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(38f, 66f, 33f, 79f, 42f, 72f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(62f, 66f, 67f, 79f, 58f, 72f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(44f, 51f, 56f, 51f, 54f, 83f, 50f, 88f, 46f, 83f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(50f, 51f, 56f, 51f, 54f, 83f, 50f, 88f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.LINE, floatArrayOf(45.5f, 63f, 54.5f, 63f), Color(0xFFB0A894), 1.4f),
            AvatarShape(AvatarShapeKind.LINE, floatArrayOf(46f, 73f, 54f, 73f), Color(0xFFB0A894), 1.4f),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(39f, 45f, 2.8f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(61f, 45f, 2.8f), Color(0xFF0A0A0A)),
        )),
        OrigamiAvatarDef("lion", "Lion", listOf(
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(50f, 8f, 63f, 20f, 80f, 20f, 81f, 38f, 92f, 50f, 81f, 63f, 80f, 81f, 63f, 82f, 50f, 94f, 37f, 82f, 20f, 81f, 19f, 63f, 8f, 50f, 19f, 38f, 20f, 20f, 37f, 20f), Color(0xFF7E7768)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(50f, 8f, 63f, 20f, 50f, 30f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(80f, 20f, 81f, 38f, 66f, 36f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(92f, 50f, 81f, 63f, 72f, 50f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(80f, 81f, 63f, 82f, 66f, 66f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(50f, 94f, 37f, 82f, 50f, 72f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(20f, 81f, 19f, 63f, 34f, 66f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(8f, 50f, 19f, 38f, 28f, 50f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(20f, 20f, 37f, 20f, 34f, 36f), Color(0xFFB0A894)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(34f, 35f, 66f, 35f, 68f, 57f, 58f, 76f, 42f, 76f, 32f, 57f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(34f, 35f, 66f, 35f, 50f, 47f), Color(0xFFD8D2C4)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(42f, 61f, 58f, 61f, 50f, 74f), Color(0xFFF4EFE6)),
            AvatarShape(AvatarShapeKind.POLY, floatArrayOf(45f, 62f, 55f, 62f, 50f, 67f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(41f, 53f, 2.8f), Color(0xFF0A0A0A)),
            AvatarShape(AvatarShapeKind.CIRCLE, floatArrayOf(59f, 53f, 2.8f), Color(0xFF0A0A0A)),
        )),
    )

    /** Unknown or legacy glyph ids fall back to the Penguin. */
    fun byId(id: String): OrigamiAvatarDef =
        all.firstOrNull { it.id == id } ?: all.first { it.id == DEFAULT_ID }

    fun isKnown(id: String): Boolean = all.any { it.id == id }
}


/**
 * One origami avatar in a fixed circular slot. The slot size is
 * always [size] regardless of selection or text scale, so swapping
 * avatars never shifts surrounding layout.
 */
@Composable
fun OrigamiAvatar(
    avatarId: String,
    size: Dp,
    modifier: Modifier = Modifier,
    selected: Boolean = false,
    contentDescription: String? = null
) {
    val def = OrigamiAvatars.byId(avatarId)
    Box(
        modifier = modifier
            .size(size)
            .clip(CircleShape)
            .background(Color(0xFF101010))
            .border(
                width = if (selected) 2.dp else 1.dp,
                color = if (selected) Ink.White else Ink.Rule,
                shape = CircleShape
            )
            .semantics {
                if (contentDescription != null) {
                    this.contentDescription = contentDescription
                }
            }
    ) {
        Canvas(Modifier.size(size)) {
            val scale = this.size.minDimension / 100f
            val circle = Path().apply {
                addOval(
                    androidx.compose.ui.geometry.Rect(
                        Offset.Zero,
                        this@Canvas.size
                    )
                )
            }
            clipPath(circle) {
                def.shapes.forEach { shape ->
                    when (shape.kind) {
                        AvatarShapeKind.POLY -> {
                            val path = Path()
                            val c = shape.coords
                            if (c.size >= 6) {
                                path.moveTo(c[0] * scale, c[1] * scale)
                                var i = 2
                                while (i + 1 < c.size) {
                                    path.lineTo(c[i] * scale, c[i + 1] * scale)
                                    i += 2
                                }
                                path.close()
                                drawPath(path, shape.fill)
                            }
                        }
                        AvatarShapeKind.CIRCLE -> {
                            val c = shape.coords
                            if (c.size >= 3) {
                                drawCircle(
                                    color = shape.fill,
                                    radius = c[2] * scale,
                                    center = Offset(c[0] * scale, c[1] * scale)
                                )
                            }
                        }
                        AvatarShapeKind.LINE -> {
                            val c = shape.coords
                            var i = 0
                            while (i + 3 < c.size) {
                                drawLine(
                                    color = shape.fill,
                                    start = Offset(c[i] * scale, c[i + 1] * scale),
                                    end = Offset(c[i + 2] * scale, c[i + 3] * scale),
                                    strokeWidth = shape.strokeWidth * scale,
                                    cap = StrokeCap.Round
                                )
                                i += 4
                            }
                        }
                    }
                }
            }
        }
    }
}

/**
 * Avatar picker grid: four across, name under each, white ring on
 * the selected animal. Tapping persists immediately via [onSelect];
 * rapid taps simply overwrite the same DataStore key, last tap wins.
 */
@Composable
fun AvatarPicker(
    selectedId: String,
    onSelect: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val haptic = LocalHapticFeedback.current
    val effective = OrigamiAvatars.byId(selectedId).id
    Column(modifier = modifier.fillMaxWidth()) {
        OrigamiAvatars.all.chunked(4).forEach { rowAvatars ->
            Row(
                Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                rowAvatars.forEach { def ->
                    val isSelected = def.id == effective
                    Column(
                        modifier = Modifier
                            .weight(1f)
                            .noRippleClickable {
                                haptic.performHapticFeedback(
                                    HapticFeedbackType.TextHandleMove
                                )
                                onSelect(def.id)
                            }
                            .semantics {
                                role = Role.RadioButton
                                selected = isSelected
                                contentDescription =
                                    "${def.name} avatar" +
                                        if (isSelected) ", selected" else ""
                            }
                            .padding(vertical = 6.dp),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        OrigamiAvatar(
                            avatarId = def.id,
                            size = 56.dp,
                            selected = isSelected
                        )
                        Spacer(Modifier.height(6.dp))
                        Text(
                            def.name,
                            style = MaterialTheme.typography.labelSmall,
                            color = if (isSelected) Ink.White else Ink.Dim,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            textAlign = TextAlign.Center
                        )
                    }
                }
                repeat(4 - rowAvatars.size) {
                    Spacer(Modifier.weight(1f))
                }
            }
            Spacer(Modifier.height(8.dp))
        }
    }
}

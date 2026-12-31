package com.abybijo.agent0

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.abybijo.agent0.data.Agent0Store
import com.abybijo.agent0.data.Checklists
import com.abybijo.agent0.data.Curriculum
import com.abybijo.agent0.data.Diagnostic
import com.abybijo.agent0.data.Progression
import com.abybijo.agent0.data.Scenarios
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

/** Aggregate progress snapshot rendered by the dashboard. */
data class Progress(
    val onboarded: Boolean = false,
    val completedBriefs: Set<String> = emptySet(),
    val checkedItems: Set<String> = emptySet(),
    val bookmarks: Set<String> = emptySet(),
    val quizBest: Int = 0,
    val quizRuns: Int = 0,
    val diagScore: Int = 0,
    val diagTaken: Boolean = false,
    val scenariosDone: Set<String> = emptySet(),
    val reduceMotion: Boolean = false,
    val scanlines: Boolean = true,
    val userName: String = "",
    // v2.0 profile fields. userAge is display-only (SRS §7.3) and is
    // deliberately not used by any locking or quiz logic below.
    val userAge: Int? = null,
    val avatarId: String = "",
    val tourCompleted: Boolean = false,
    val profilePromptDismissed: Boolean = false,
    val loaded: Boolean = false,
    val lastPosition: String = "",
    // v2.0 personal notes (SRS §7.4). Local only; never part of the
    // certificate or any share payload.
    val notes: Map<String, String> = emptyMap(),
    // v2.0 Phase 5d final exam (user decision 2026-10-27).
    val finalExamPassed: Boolean = false,
    val finalExamDate: Long = 0L
) {
    val briefFraction: Float
        get() = if (Curriculum.totalBriefs == 0) 0f
        else completedBriefs.size.toFloat() / Curriculum.totalBriefs

    val checklistFraction: Float
        get() = if (Checklists.totalItems == 0) 0f
        else checkedItems.size.toFloat() / Checklists.totalItems

    val scenarioFraction: Float
        get() = if (Scenarios.all.isEmpty()) 0f
        else scenariosDone.size.toFloat() / Scenarios.all.size

    val diagFraction: Float
        get() = if (Diagnostic.maxScore == 0) 0f else diagScore.toFloat() / Diagnostic.maxScore

    /** Overall clearance 0..1, weighted toward actually reading the material. */
    val clearance: Float
        get() = (briefFraction * 0.5f + checklistFraction * 0.2f +
            scenarioFraction * 0.15f + diagFraction * 0.15f).coerceIn(0f, 1f)

    val rank: String
        get() = when {
            clearance >= 0.95f -> "AGENT-0"
            clearance >= 0.75f -> "OPERATIVE"
            clearance >= 0.5f -> "FIELD AGENT"
            clearance >= 0.25f -> "TRAINEE"
            clearance > 0f -> "RECRUIT"
            else -> "UNCLEARED"
        }

    /** Next unread brief key, or null if the curriculum is complete. */
    val nextBriefKey: String?
        get() = Curriculum.orderedKeys.firstOrNull { it !in completedBriefs }

    fun isBriefDone(chapterId: String, briefId: String) =
        "$chapterId/$briefId" in completedBriefs

    // ── v2.0 locking (SRS §4), via Progression ────────────────────────
    fun isBriefAccessible(chapterId: String, briefId: String): Boolean =
        Progression.isAccessible(Curriculum.orderedKeys, completedBriefs, "$chapterId/$briefId")

    fun prerequisiteFor(chapterId: String, briefId: String): String? =
        Progression.prerequisiteKey(Curriculum.orderedKeys, "$chapterId/$briefId")

    val isCertificateUnlocked: Boolean
        get() = Progression.isCertificateUnlocked(
            Curriculum.orderedKeys, completedBriefs, finalExamPassed
        )

    /**
     * v2.0.1 exam gate (user decision 2026-10-27): the final exam opens
     * only after ALL briefs are complete AND at least 35% of the drills
     * are done. 35% of 338 drills, rounded up, is 119 drills.
     */
    val drillsRequiredForExam: Int
        get() = (Scenarios.all.size * 35 + 99) / 100

    val examDrillsRemaining: Int
        get() = (drillsRequiredForExam - scenariosDone.size).coerceAtLeast(0)

    /** All briefs done, enough drills done, exam still to pass. */
    val isExamReady: Boolean
        get() = Curriculum.orderedKeys.isNotEmpty() &&
            Curriculum.orderedKeys.all { it in completedBriefs } &&
            scenariosDone.size >= drillsRequiredForExam && !finalExamPassed

    val certificateRemaining: Int
        get() = Progression.remainingForCertificate(Curriculum.orderedKeys, completedBriefs).size

    fun chapterDone(chapterId: String): Int =
        Curriculum.chapter(chapterId)?.briefs?.count { "$chapterId/${it.id}" in completedBriefs } ?: 0
}

class AppViewModel(app: Application) : AndroidViewModel(app) {

    private val store = Agent0Store(app.applicationContext)

    /**
     * DataStore exposes each key as its own Flow. We fold them in
     * strongly-typed groups rather than casting through a List<Any> —
     * no unchecked casts anywhere.
     */
    private data class Learning(
        val onboarded: Boolean,
        val briefs: Set<String>,
        val checks: Set<String>,
        val marks: Set<String>
    )

    private data class Scores(
        val quizBest: Int,
        val quizRuns: Int,
        val diagScore: Int,
        val diagTaken: Boolean
    )

    private data class Prefs(
        val scenarios: Set<String>,
        val reduceMotion: Boolean,
        val scanlines: Boolean,
        val userName: String
    )

    private data class Profile(
        val userAge: Int?,
        val avatarId: String,
        val tourCompleted: Boolean,
        val profilePromptDismissed: Boolean,
        val lastPosition: String
    )

    private data class Exam(
        val passed: Boolean,
        val date: Long
    )

    private val learning = combine(
        store.onboarded, store.completedBriefs, store.checkedItems, store.bookmarks
    ) { onboarded, briefs, checks, marks -> Learning(onboarded, briefs, checks, marks) }

    private val scores = combine(
        store.quizBest, store.quizRuns, store.diagScore, store.diagTaken
    ) { best, runs, diag, taken -> Scores(best, runs, diag, taken) }

    private val prefs = combine(
        store.scenariosDone, store.reduceMotion, store.scanlines, store.userName
    ) { done, motion, scan, name -> Prefs(done, motion, scan, name) }

    private val profile = combine(
        store.userAge, store.avatarId, store.tourCompleted,
        store.profilePromptDismissed, store.lastPosition
    ) { age, avatar, tour, dismissed, last ->
        Profile(age, avatar, tour, dismissed, last)
    }

    private val exam = combine(
        store.finalExamPassed, store.finalExamDate
    ) { passed, date -> Exam(passed, date) }

    // NOTE: kotlinx combine's typed overloads cap out at five sources
    // (the original comment was right) — so the exam group is folded
    // in with a second, two-source combine via copy(), not a sixth
    // source on the main combine.
    private val baseProgress: Flow<Progress> = combine(
        learning, scores, prefs, profile, store.notes
    ) { l, s, p, pr, notes ->
        Progress(
            loaded = true,
            onboarded = l.onboarded,
            completedBriefs = l.briefs,
            checkedItems = l.checks,
            bookmarks = l.marks,
            quizBest = s.quizBest,
            quizRuns = s.quizRuns,
            diagScore = s.diagScore,
            diagTaken = s.diagTaken,
            scenariosDone = p.scenarios,
            reduceMotion = p.reduceMotion,
            scanlines = p.scanlines,
            userName = p.userName,
            userAge = pr.userAge,
            avatarId = pr.avatarId,
            tourCompleted = pr.tourCompleted,
            profilePromptDismissed = pr.profilePromptDismissed,
            lastPosition = pr.lastPosition,
            notes = notes
        )
    }

    val progress: StateFlow<Progress> = combine(baseProgress, exam) { base, ex ->
        base.copy(finalExamPassed = ex.passed, finalExamDate = ex.date)
    }.stateIn(viewModelScope, SharingStarted.Eagerly, Progress())

    fun completeOnboarding(name: String = "") = viewModelScope.launch {
        if (name.isNotBlank()) store.setUserName(name)
        // Onboarding already offered the name field; never gate the
        // user with the name prompt immediately afterwards.
        store.setProfilePromptDismissed(true)
        store.setOnboarded(true)
    }
    fun setUserName(name: String) = viewModelScope.launch { store.setUserName(name) }
    fun setUserAge(age: Int?) = viewModelScope.launch { store.setUserAge(age) }
    fun setAvatarId(id: String) = viewModelScope.launch { store.setAvatarId(id) }
    fun setTourCompleted(v: Boolean) = viewModelScope.launch { store.setTourCompleted(v) }
    fun setProfilePromptDismissed(v: Boolean) =
        viewModelScope.launch { store.setProfilePromptDismissed(v) }
    fun setLastPosition(key: String) = viewModelScope.launch { store.setLastPosition(key) }
    fun setNote(key: String, text: String) = viewModelScope.launch { store.setNote(key, text) }
    fun deleteNote(key: String) = viewModelScope.launch { store.deleteNote(key) }
    fun toggleBrief(key: String) = viewModelScope.launch { store.toggleBriefComplete(key) }
    fun markBrief(key: String) = viewModelScope.launch { store.markBriefComplete(key) }
    fun toggleCheck(key: String) = viewModelScope.launch { store.toggleCheckItem(key) }
    fun resetChecklist(id: String) = viewModelScope.launch { store.resetChecklist(id) }
    fun toggleBookmark(key: String) = viewModelScope.launch { store.toggleBookmark(key) }
    fun recordQuiz(score: Int) = viewModelScope.launch { store.recordQuiz(score) }
    fun recordDiagnostic(score: Int) = viewModelScope.launch { store.recordDiagnostic(score) }
    fun setFinalExamPassed(dateMillis: Long) =
        viewModelScope.launch { store.setFinalExamPassed(dateMillis) }
    fun markScenario(id: String) = viewModelScope.launch { store.markScenarioDone(id) }
    fun setReduceMotion(v: Boolean) = viewModelScope.launch { store.setReduceMotion(v) }
    fun setScanlines(v: Boolean) = viewModelScope.launch { store.setScanlines(v) }
    fun wipe() = viewModelScope.launch { store.wipeAll() }
}

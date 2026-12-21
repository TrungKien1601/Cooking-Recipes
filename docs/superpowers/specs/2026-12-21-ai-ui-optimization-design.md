# Design: AI, Prompt Personalization & UI Optimization (Hướng B)

**Date:** 2026-12-21
**Status:** Approved by user (Hướng B — optimal core package; Mobile Palette Lựa chọn 2)

## Intent & Why
Fix real safety/billing bugs in the AI pipeline (dropped allergies, unsafe allergen fallback, charging quota before Gemini succeeds, unescaped regexes, pantry ignoring user survey), raise recipe-generation quality with structured survey-personalized prompts, eliminate repeated Mobile image-search calls, and refresh Mobile & Web Admin visuals using `ui-ux-pro-max` guidance without adding dependencies or bloated abstractions.

## Goals
- Persist user self-reported `allergies` in `UserProfile` and never recommend allergen-containing recipes in survey results or pantry suggestions (no unfiltered fallback).
- Pre-check AI quota before calling Gemini and consume quota only after a valid AI response.
- Harden `server/config/gemini.js` with `systemInstruction`, `maxOutputTokens`, `abortSignal` timeout, and JSON parse helper/fallback.
- Share one small `server/utils/personalization.js` module across `survey.service.js` and `scan.service.js`.
- Upgrade `SurveyPrompt.js` & `scanPrompts.js` with macro gram math, per-meal calorie splits, health-condition rules, bilingual schemas, and prompt-injection fences.
- Cache nutrition analysis results (bounded in-memory `Map`) to cut repeated Gemini cost/latency.
- Cache `UtilService.searchImage(foodName)` futures in `HomePage` to prevent rebuild request spam.
- Apply **Lựa chọn 2** palette (`#9A3412` terracotta primary, `#C2410C` burnt orange secondary, `#059669` fresh emerald accent, `#FFFBEB` cream background, `#FFFFFF` card, `#F8F2F0` muted, `#F2E6E2` border, `#0F172A` foreground, `#475569` muted text, `#DC2626` destructive) across `AppColors`, `ThemeData`, and `HomePage`.
- Upgrade Admin Web `Statistical`, `PendingRecipes`, `AppSidebar`, and Tailwind utilities while preserving Light/Dark mode support.

## Non-Goals
- No `graphifyy` installation (not requested).
- No new npm or pub dependencies.
- No broad rewrite of secondary screens (`FilterScreen`, `BlogScreen`, `Recipes.jsx`) beyond shared `ThemeData` / `AppColors` inheritance.

## Approaches Considered
- **A (Bugfixes + Prompts only):** Fastest, leaves UI & image-spam bug unchanged.
- **B (Core package — Selected):** Fixes all safety/quota/AI bugs, optimizes prompts, fixes HomePage image caching, and refreshes Mobile + Admin primary surfaces with full tests.
- **C (Full overhaul + graphify install):** High regression risk and unrequested dependency/scope expansion.

## Calls Left to Builder
- Cache size cap: 200 entries for nutrition analysis cache.
- Default Gemini timeout: 30s (`AbortSignal.timeout(30000)` or `AbortController`), `maxOutputTokens: 4096`.
- Existing `assertAndConsumeAiQuota` export preserved for backward compatibility while new services use `assertAiQuotaAvailable` + `consumeAiQuota`.

# AI, Personalization & UI Optimization Implementation Plan

> **For agentic workers:** Execute task-by-task using TDD checks where behavior changes. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix allergen-safety, quota-charging, regex, and AI-caching bugs; upgrade survey-personalized Gemini prompts; and polish Mobile (`user/`) and Web Admin (`admin/`) primary UIs.

**Architecture:** Extract one shared `server/utils/personalization.js` module for restriction normalization, injection sanitization, allergen-safe recipe filtering, and prompt profile formatting; split quota into pre-check + post-success consume; apply the user-selected Terracotta/Emerald/Cream palette in `user/` via `AppColors` & `ThemeData`; and refine `admin/` dashboard cards, skeletons, and sidebar states while retaining Light/Dark mode.

**Tech Stack:** Node.js/Express 5, Mongoose, `@google/genai`, `node:test`, Flutter/Dart (`google_fonts`, Material 3), React 18, Tailwind CSS, Vite.

**Spec:** `docs/superpowers/specs/2026-12-21-ai-ui-optimization-design.md`

## Global Constraints
- Zero new npm or pub dependencies.
- Keep `assertAndConsumeAiQuota`, `mealPlanSchema`, and canonical Vietnamese DB enum values (`'Dễ'`, `'Trung bình'`, `'Khó'`, `'Chờ duyệt'`, `'Đã duyệt'`, `'Từ chối'`) intact for backward compatibility.
- Keep Mobile `AppColors` contrast >= 4.5:1 for normal text and Web Admin Light/Dark mode working.
- Keep `user/lib/` fully localized through existing `AppL10n` / `context.l10n` / `DomainLocalizer`.

## Review Focus
- User enters free-text allergy containing regex metacharacters like `"tôm (luộc)"` or `"egg [raw]"`: must not crash and must exclude matching dishes.
- User is allergic to `"tôm"` while DB stores `"Tôm tươi"`: must exclude `"Tôm tươi"` (accent-insensitive substring match) and never fall back to unfiltered dishes when 0 safe matches remain.
- Gemini fails with 500/timeout/invalid JSON: user's daily AI quota must NOT be decremented.
- User completes survey with vegetarian diet + peanut allergy, then asks pantry AI suggestions: prompt must receive `<user_profile>` + `<strict_allergies>`, and local DB matches must exclude allergens.
- Same ingredients + servings analyzed twice for nutrition: second call returns cached JSON without calling Gemini or consuming quota.

---

### Task 1: Server Schema, Gemini Hardening & Safe Quota Flow
**Files:**
- Modify: `server/models/UserProfile.js`
- Modify: `server/config/gemini.js`
- Modify: `server/services/user/quota.service.js`
- Test: `server/tests/core.test.js`

- [ ] Add `allergies: { type: [String], default: [] }` to `UserProfile`.
- [ ] Extend `generateStructuredContent` in `gemini.js` with optional `systemInstruction`, `maxOutputTokens` (`4096`), `timeoutMs` (`30000` via `AbortController`), and exported `parseJsonResponse(text)`.
- [ ] Split `quota.service.js` with `assertAiQuotaAvailable(userId, lang)` (no increment) and `consumeAiQuota(userId, lang)` (atomic increment after AI success); keep `assertAndConsumeAiQuota`.

### Task 2: Shared Personalization, Prompt Upgrade & Service Integration
**Files:**
- Create: `server/utils/personalization.js`
- Modify: `server/utils/SurveyPrompt.js`
- Modify: `server/utils/scanPrompts.js`
- Modify: `server/services/user/survey.service.js`
- Modify: `server/services/user/scan.service.js`
- Modify: `server/services/user/recipe.service.js`
- Test: `server/tests/core.test.js`

- [ ] Implement `sanitizeUserText`, `splitRestrictions`, `buildRestrictionList`, `computeMacroTargets`, `filterSafeRecipes`, and `formatProfilePromptContext` in `server/utils/personalization.js`.
- [ ] Add bilingual `buildMealPlanSchema(lang)`, `getMealPlanSystemInstruction(lang)`, meal calorie split (`20-25%` / `30-35%` / `10-15%` / `25-30%`), macro math check, health-condition rules, and XML injection fences to `SurveyPrompt.js`.
- [ ] Add `getRecipeSuggestionSystemInstruction(lang)` and `<strict_allergies>` section to `scanPrompts.js`.
- [ ] Wire `survey.service.js`, `scan.service.js`, and `recipe.service.js` to use pre-check + post-success quota, `escapeRegExp`, `"Khác"` fix, `UserProfile` personalization in pantry suggestions, allergen-safe filtering with zero unsafe fallback, and bounded 200-entry nutrition cache.
- [ ] Add unit tests in `server/tests/core.test.js` covering all 5 Review Focus cases and run `npm test`.

### Task 3: Mobile Design System & HomePage Overhaul (`user/`)
**Files:**
- Modify: `user/lib/core/constants/app_colors.dart`
- Modify: `user/lib/main.dart`
- Modify: `user/lib/features/home/presentation/screens/homepage_screen.dart`
- Test: `user/test/widget/ui_widgets_test.dart`

- [ ] Update `AppColors` to Terracotta `#9A3412` / Burnt Orange `#C2410C` / Emerald `#059669` / Cream `#FFFBEB` tokens.
- [ ] Upgrade `MaterialApp` `ThemeData` in `main.dart` (`ColorScheme`, `GoogleFonts.nunitoSansTextTheme`, `AppBarTheme`, `InputDecorationTheme`, `ElevatedButtonThemeData`, `CardThemeData`, `SnackBarThemeData`).
- [ ] Refactor `homepage_screen.dart` to use `AppColors.*`, cache `UtilService.searchImage(foodName)` futures in `_aiImageFutures` (reset on refresh/new profile), add animated AI carousel page indicators (respecting `MediaQuery.disableAnimationsOf`), crisp metadata pills, active filter badge dot, warm drawer header gradient, and accessible tooltips/hit targets >= 48dp.
- [ ] Add widget/theme sanity test verifying updated `AppColors` primary/background/accent tokens and run `dart analyze lib test` + `flutter test`.

### Task 4: Web Admin Visual Polish (`admin/`)
**Files:**
- Modify: `admin/src/index.css`
- Modify: `admin/src/components/dashboardwidgets/Statistical.jsx`
- Modify: `admin/src/components/dashboardwidgets/PendingRecipes.jsx`
- Modify: `admin/src/layout/AppSidebar.jsx`

- [ ] Add subtle focus-visible & tabular-nums helpers in `admin/src/index.css`.
- [ ] Replace `"..."` loading states with pulse skeletons in `Statistical.jsx` & `PendingRecipes.jsx`, sharpen contrast (`gray-600` on light surfaces), add hover elevation, User/AI source pills, and active sidebar accent bar.
- [ ] Verify with `npm run lint` and `npm run build` in `admin/`.

### Task 5: Final Verification & Prompt Guide
- [ ] Re-run `server` `npm test`, `admin` `npm run lint && npm run build`, and `user` `dart analyze lib test && flutter test`.
- [ ] Summarize changes, test results, and personalized culinary prompt-writing guide in Vietnamese.

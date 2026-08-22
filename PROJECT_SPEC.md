# Flurre Project Specification

## 1. Project Goal
Flurre is a personal-use-first anime/media application for Android and Windows, built from a shared Flutter codebase. It should provide a modern streaming-app-style experience with original Flurre UI, branding, assets, and interaction decisions. The planned experience prioritizes fast navigation and playback, a library/watchlist, Continue Watching, watch history, search, multiple pluggable sources/extensions, and optional synchronization between devices. The application should support automatic extension updates and may be prepared for public release later.

## 2. Platforms
- Android
- Windows
- Shared Flutter/Dart codebase
- Platform-specific implementations when necessary, behind suitable abstractions

## 3. Core User Experience
Planned capabilities include:
- Home
- Continue Watching
- Watchlist
- History
- Search
- Anime/media details
- Episode selection
- Player
- Settings
- Extension/source management

The UI may be inspired by common streaming-app UX patterns, but must use original Flurre branding, layout decisions, assets, and styling rather than copying proprietary UI.

## 4. Local Data
Local persistent storage is planned for:
- Watch history
- Continue Watching position
- Watchlist
- Favorites
- User preferences
- Cached metadata
- Extension information and settings

The exact database package is not finalized.

## 5. Extension Architecture
Flurre should eventually support a modular extension/source system. Extensions should:
- Provide source and search functionality through a defined interface.
- Be independently updateable and include version information.
- Be discoverable from a trusted repository or index.
- Allow the app to check for updates without requiring manual installation of every extension.
- Be isolated from the core application as much as practical.

Source integrations must respect applicable laws, copyright, access controls, and service terms. The architecture must not assume that any particular existing application or extension architecture will be copied.

## 6. Unified Search
Search should eventually search across enabled sources, normalize titles and aliases where possible, deduplicate equivalent results, and present one logical media item instead of unnecessary duplicates. A logical item should be able to associate multiple available sources and alternate titles/aliases. Results should be ranked sensibly and should avoid unrelated results merely because another extension returned them.

## 7. Playback
Playback must be separated from source and search logic. The plan includes:
- Multiple playable sources
- Source selection and fallback
- Resume position
- Playback history
- Buffering and loading states
- Error handling
- Quality selection when legitimately available
- Caching or preloading only where technically and legally appropriate

Flurre cannot promise to make a slow remote source faster. The application should optimize the parts it controls.

## 8. Performance
Planned optimizations include metadata caching, efficient local database queries, connection reuse where appropriate, lazy loading, image caching, smart source selection, background metadata operations, and minimal unnecessary network requests. Reliability and correctness must not be sacrificed for superficial speed.

## 9. Sync
Google Drive is being considered for optional synchronization. Potential sync data includes watch history, Continue Watching positions, watchlist, favorites, and preferences. Video or other media content must not be uploaded as part of sync. The exact Google Drive implementation is not finalized.

## 10. Extension Updates
Planned extension update capabilities include:
- Trusted extension repository or index
- Version checking
- Automatic or user-approved updates
- Integrity and security checks
- Rollback and error handling

The exact implementation is not finalized.

## 11. Application Updates
Flurre should have an update mechanism appropriate to Android and Windows. It must not assume that one update mechanism works identically on both platforms. Implementation is not planned yet.

## 12. Privacy and Security
- Personal data should remain local by default.
- Synchronization should be optional.
- Collected data should be minimized.
- Credentials must never be stored insecurely.
- Logs must not expose private user information.
- External data must be validated.
- Extensions must be treated as potentially untrusted code or data.
- Updates must use secure mechanisms.

## 13. Technology Direction
Current direction:
- Flutter
- Dart
- Git/GitHub
- Android Studio
- VS Code

Possible future technologies include a local database, state management, networking, media playback, the Google Drive API, and extension infrastructure. Specific packages must not be locked into the architecture unless explicitly approved by the Technical Lead.

## 14. Project Structure
The following is a proposed conceptual high-level structure only:

```text
lib/
  app/
  core/
  features/
  data/
  domain/
  presentation/
  extensions/
  services/
```

These directories should not be created as part of this specification.

## 15. AI Development Workflow
AI agents are assistants, not architecture owners.

Roles:
- ChatGPT: Technical Lead for architecture, planning, review, debugging, and final decisions.
- Claude: Primary implementation assistant.
- GitHub Copilot: Local coding assistance and implementation.
- Gemini: Flutter/Android-specific troubleshooting and alternative solutions when needed.
- Other free models: Optional secondary review or boilerplate assistance.

Rules:
- Work on one clearly defined task at a time.
- No AI may silently redesign the architecture.
- Avoid large, uncontrolled code generation.
- Review all changes.
- Commit before major milestones.
- Keep the project buildable after each milestone.

## 16. Development Phases
The preliminary order is:

1. Phase 0 - Environment and repository
2. Phase 1 - Architecture/specification
3. Phase 2 - Application shell and navigation
4. Phase 3 - Design system/UI
5. Phase 4 - Local database
6. Phase 5 - Library/watchlist/history
7. Phase 6 - Continue Watching
8. Phase 7 - Search architecture
9. Phase 8 - Extension architecture
10. Phase 9 - Source integrations
11. Phase 10 - Playback
12. Phase 11 - Sync
13. Phase 12 - Extension update system
14. Phase 13 - Application update system
15. Phase 14 - Testing, optimization, and release preparation

These phases are subject to Technical Lead approval.

## 17. Current Status
- Flutter 3.47.1 stable
- Dart 3.13.1
- Git repository initialized
- GitHub remote configured
- Initial Flutter project committed and pushed to `main`
- Android SDK installed
- Android license status currently reports `unknown` in `flutter doctor`
- Windows Visual Studio C++ toolchain is not currently installed
- Application implementation has not started

## 18. Decisions Pending
The following decisions require Technical Lead approval:
- Final state-management solution
- Final database solution
- Final media-player solution
- Exact extension model
- Extension security model
- Metadata provider strategy
- Search and deduplication strategy
- Google Drive sync design
- Application update mechanism
- Extension update mechanism
- Final UI design
- Application branding

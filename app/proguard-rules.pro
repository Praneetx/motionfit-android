# Release builds use R8 full mode with resource shrinking. AndroidX, Hilt,
# Room, and Compose ship their own consumer rules, and the app performs no
# reflection-based lookups, so no additional keep rules are currently needed.

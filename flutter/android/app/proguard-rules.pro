# R8 keep rules for Motionfit's manifest components. Flutter's Gradle plugin
# already applies its own rules plus proguard-android-optimize.txt; these keep
# the native bridge, foreground service, receivers and application class stable
# when referenced by the Android framework.
-keep class io.github.praneetx.motionfit.** { *; }
-keepattributes *Annotation*, InnerClasses, Signature

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    val configureNamespace = { p: Project ->
        if (p.plugins.hasPlugin("com.android.application") ||
            p.plugins.hasPlugin("com.android.library")) {
            val android = p.extensions.findByName("android")
            if (android != null) {
                // 1. Force Compile SDK version to 34 ONLY for flutter_app_badger to resolve lStar AAPT linking errors
                if (p.name == "flutter_app_badger") {
                    try {
                        val setCompileSdk = android.javaClass.getMethod("setCompileSdk", Int::class.javaPrimitiveType ?: Int::class.java)
                        setCompileSdk.invoke(android, 34)
                    } catch (e: Exception) {}

                    try {
                        val setCompileSdkVersion = android.javaClass.getMethod("setCompileSdkVersion", Int::class.javaPrimitiveType ?: Int::class.java)
                        setCompileSdkVersion.invoke(android, 34)
                    } catch (e: Exception) {}
                }

                // 2. Inject Namespace if missing to resolve AGP 8.0+ strict compilation rules
                try {
                    val getNamespace = android.javaClass.getMethod("getNamespace")
                    val setNamespace = android.javaClass.getMethod("setNamespace", String::class.java)
                    if (getNamespace.invoke(android) == null) {
                        if (p.name == "flutter_app_badger") {
                            setNamespace.invoke(android, "fr.g123k.flutterappbadge.flutterappbadger")
                        } else {
                            setNamespace.invoke(android, "com.example.nihara.${p.name}")
                        }
                    }
                } catch (e: Exception) {
                    // Safe catch
                }
            }
        }
    }
    if (state.executed) {
        configureNamespace(this)
    } else {
        afterEvaluate {
            configureNamespace(this)
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

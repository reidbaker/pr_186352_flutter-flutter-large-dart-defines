plugins {
    base
}

// Simulate configuration delay (e.g. dependency resolution, network checks)
println("Configuring project... (Thread: ${Thread.currentThread().id})")
Thread.sleep(3000)

// -----------------------------------------------------------------------------
// 1. Broken / Non-Isolated (Direct Java File read from shared local.properties)
// -----------------------------------------------------------------------------
val localPropsFile = java.io.File(projectDir, "sub/local.properties")
val localProps = java.util.Properties()
if (localPropsFile.exists()) {
    java.io.FileInputStream(localPropsFile).use { localProps.load(it) }
}
val dartDefinesBroken = localProps.getProperty("flutter.dart-defines") ?: ""

tasks.register("testBrokenCache") {
    inputs.property("dartDefines", dartDefinesBroken)
    doLast {
        val value = inputs.properties["dartDefines"]
        println("Broken Implementation output: '${value}'")
    }
}

// -----------------------------------------------------------------------------
// 2. Correct / Isolated (Reads from build-specific property file)
// -----------------------------------------------------------------------------
val definesFilePath = project.findProperty("dart-defines-file")?.toString() ?: "sub/local.properties"
val isolatedPropsFile = java.io.File(projectDir, definesFilePath)
val isolatedProps = java.util.Properties()
if (isolatedPropsFile.exists()) {
    java.io.FileInputStream(isolatedPropsFile).use { isolatedProps.load(it) }
}
val dartDefinesIsolated = isolatedProps.getProperty("flutter.dart-defines") ?: ""

tasks.register("testIsolatedCache") {
    inputs.property("dartDefines", dartDefinesIsolated)
    doLast {
        val value = inputs.properties["dartDefines"]
        println("Isolated Implementation output: '${value}'")
    }
}

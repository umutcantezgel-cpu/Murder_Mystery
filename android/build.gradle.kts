// Die Teile von Flutter gibt es nur dort. Ohne diese Angabe fragt Gradle zuerst bei Maven Central nach, und
// der Bau bricht ab, sobald Maven Central wegen zu vieler Anfragen (429) ablehnt.
val flutterAblage = (System.getenv("FLUTTER_STORAGE_BASE_URL") ?: "https://storage.googleapis.com") + "/download.flutter.io"

allprojects {
    repositories {
        exclusiveContent {
            forRepository { maven { url = uri(flutterAblage) } }
            filter { includeGroup("io.flutter") }
        }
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

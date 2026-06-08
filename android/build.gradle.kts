allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.buildDir = file("../build")
subprojects {
    project.buildDir = file("${rootProject.buildDir}/${project.name}")
}
subprojects {
    project.evaluationDependsOn(":app")
}

// Ensure all Android subprojects use a sufficiently recent compileSdk


tasks.register<Delete>("clean") {
    delete(rootProject.buildDir)
}
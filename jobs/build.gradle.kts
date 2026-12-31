plugins {
    java
    id("org.springframework.boot") version "4.2.1"
}

group = "com.studio71.deensathi"

java {
    toolchain { languageVersion = JavaLanguageVersion.of(17) }
}

repositories { mavenCentral() }

dependencies {
    implementation(platform(org.springframework.boot.gradle.plugin.SpringBootPlugin.BOM_COORDINATES))
    implementation("org.springframework.boot:spring-boot-starter-jackson")
    testImplementation("org.springframework.boot:spring-boot-starter-test")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

tasks.processResources {
    // One list of switches for the app, the panel and this job.
    from("../firebase") { include("switches.json", "remoteconfig.template.json", "push_screens.json") }
    from("../assets/data") { include("districts.json") }
}

tasks.bootJar { archiveFileName = "deensathi-jobs.jar" }

tasks.test {
    useJUnitPlatform()
    // The Firestore tests need the emulator (firebase/test/run.sh); never
    // reuse a result from a run without it.
    inputs.property("emulator", System.getenv("FIRESTORE_EMULATOR_HOST") ?: "")
    testLogging { events("failed", "skipped"); exceptionFormat = org.gradle.api.tasks.testing.logging.TestExceptionFormat.FULL }
}

# Gradle Configuration Cache & Parallel Build Repro Project

This project contains mock configurations and validator scripts designed to demonstrate the two major regressions introduced by PR #186352 (which moves `dart-defines` to `local.properties`).

---

## 1. Files & Structure

* **`build.gradle.kts`**: Contains the mock Gradle build script.
  * Replicates the PR's direct Java File I/O approach to read `dart-defines`.
  * Implements the correct `providers.fileContents` API approach.
  * Simulates build configuration delays (essential for demonstrating race conditions).
* **`validate_cache_compliance.sh`**: Validates configuration cache compliance.
  * Shows how Gradle handles standard Java File I/O vs the Providers API.
  * Demonstrates that standard Java File I/O is non-compliant and breaks under strict configuration cache sandboxing or when reading files outside the project root (e.g. in add-to-app).
* **`run_parallel_race.sh`**: Replicates a race condition caused by parallel/concurrent builds.
  * Starts concurrent Gradle builds to show how a shared properties file (`local.properties`) gets clobbered, leading to process contamination.
  * Shows how an isolated command-line passed file path (`-Pdart-defines-file`) provides complete build safety.

---

## 2. Running the Validators

Ensure you make the scripts executable before running:

```bash
chmod +x validate_cache_compliance.sh run_parallel_race.sh
```

### Validate Configuration Cache Compliance
```bash
./validate_cache_compliance.sh
```

### Validate Parallel Build Clobbering / Race Conditions
```bash
./run_parallel_race.sh
```

---

## 3. Summary of Findings & Design Solutions

### Issue 1: Configuration Cache Compliance
* **Problem**: Eagerly reading files during the configuration phase using standard Java I/O (`FileInputStream`) is non-compliant. Future Gradle versions (and strict configuration sandboxes) block this, and it fails to track files outside the project hierarchy (e.g., in add-to-app source dependencies).
* **Solution**: Use Gradle's `providers.fileContents` API to dynamically load properties as a provider.

### Issue 2: Parallel Build Race Conditions
* **Problem**: Pushing configuration state into a shared file (`local.properties`) destroys process-level build isolation. Concurrent builds clobber each other's parameters, causing random compilation failures or wrong flags to build.
* **Solution**: Write the `dart-defines` list to a build-variant-specific temporary file (e.g., `build/app/intermediates/flutter/<variant_name>/dart_defines.properties`) and pass the file path as a Gradle parameter: `-Pdart-defines-file=...`.

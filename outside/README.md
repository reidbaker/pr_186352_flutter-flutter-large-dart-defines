# Outside Configuration Directory

This directory is used by the test validator scripts in `../config_cache_repro` to simulate files located outside of the Gradle project root.

In Flutter **add-to-app** architectures, the Flutter module lives in a separate directory outside the main Android host application's project tree (which serves as the root Gradle project). 

Writing and reading properties files (like `local.properties`) in this directory replicates that environment. It demonstrates how standard Java File I/O fails to invalidate the configuration cache because the files are outside the host app's watched tree, while the Gradle `providers` API correctly tracks and invalidates them.

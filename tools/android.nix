{ pkgs ? import <nixpkgs> { config = { android_sdk.accept_license = true; allowUnfree = true; }; } }:
let a = pkgs.androidenv.composeAndroidPackages { platformVersions = [ "36" ]; buildToolsVersions = [ "36.0.0" ]; includeEmulator = false; includeSystemImages = false; includeNDK = false; };
in pkgs.mkShell { packages = [ a.androidsdk pkgs.jdk17 ]; ANDROID_SDK = "${a.androidsdk}/libexec/android-sdk"; JAVA_HOME = "${pkgs.jdk17.home}"; }

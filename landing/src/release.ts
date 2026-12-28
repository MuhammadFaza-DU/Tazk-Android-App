import { readFileSync } from "node:fs";
import path from "node:path";

// The APK lives in GitHub Releases, so version.json is the source of truth here.
const release = JSON.parse(readFileSync(path.join(process.cwd(), "public", "version.json"), "utf8"));

export const version: string = release.version ?? "";
export const sha256: string = release.sha256 ?? "";
export const apkReady = /^[0-9a-f]{64}$/.test(sha256);
export const apkHref = "/downloads/tazk.apk";
export const repoHref = "https://github.com/MuhammadFaza-DU/Tazk-Android-App";

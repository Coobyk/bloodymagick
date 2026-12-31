#!/usr/bin/env python3
"""Report files belonging to the original language after a port."""

import argparse
import fnmatch
import json
import os
import sys
from pathlib import Path

LANGUAGE_RULES = {
    "java": ((".java",), ("pom.xml", "build.gradle", "build.gradle.kts",
                          "settings.gradle", "settings.gradle.kts")),
    "kotlin": ((".kt", ".kts"), ("build.gradle", "build.gradle.kts",
                                 "settings.gradle", "settings.gradle.kts")),
    "python": ((".py", ".pyi", ".pyw"), ("pyproject.toml", "setup.py", "setup.cfg",
                                         "Pipfile", "requirements*.txt")),
    "javascript": ((".js", ".jsx", ".mjs", ".cjs"), ("package.json",)),
    "typescript": ((".ts", ".tsx", ".mts", ".cts"), ("package.json", "tsconfig.json")),
    "go": ((".go",), ("go.mod", "go.sum")),
    "rust": ((".rs",), ("Cargo.toml",)),
    "c": ((".c", ".h"), ("CMakeLists.txt",)),
    "cpp": ((".cpp", ".cc", ".cxx", ".hpp", ".hh", ".hxx", ".h"), ("CMakeLists.txt",)),
    "csharp": ((".cs", ".csproj", ".sln"), ()),
    "ruby": ((".rb", ".gemspec"), ("Gemfile", "Gemfile.lock", "Rakefile", "*.gemspec")),
    "php": ((".php",), ("composer.json",)),
    "swift": ((".swift",), ("Package.swift",)),
    "scala": ((".scala", ".sc"), ("build.sbt",)),
    "haskell": ((".hs", ".lhs"), ("cabal.project", "*.cabal")),
    "elixir": ((".ex", ".exs"), ("mix.exs",)),
    "erlang": ((".erl", ".hrl"), ("rebar.config",)),
    "dart": ((".dart",), ("pubspec.yaml",)),
    "lua": ((".lua",), ()),
    "r": ((".r",), ()),
    "julia": ((".jl",), ()),
    "shell": ((".sh", ".bash", ".zsh"), ()),
    "zig": ((".zig",), ("build.zig",)),
    "nim": ((".nim",), ("*.nimble",)),
    "clojure": ((".clj", ".cljs", ".cljc"), ("deps.edn", "project.clj")),
    "ocaml": ((".ml", ".mli", ".mll", ".mly"), ("dune", "dune-project")),
    "fsharp": ((".fs", ".fsx", ".fsproj"), ()),
    "objective-c": ((".m", ".mm"), ()),
    "assembly": ((".asm", ".s"), ()),
    "solidity": ((".sol",), ()),
    "vue": ((".vue",), ()),
    "svelte": ((".svelte",), ()),
    "blood": ((".blood",), ()),
}

DEFAULT_EXCLUDE_DIRS = {
    ".git", ".hg", ".svn", "node_modules", "target", "build", "dist", "out",
    ".next", ".nuxt", ".gradle", ".idea", ".vscode", "__pycache__", ".venv",
    "venv", ".tox", ".mypy_cache", ".pytest_cache", ".cache", ".ruff_cache",
    "coverage", "vendor", "bin", "obj",
}


def parse_args():
    parser = argparse.ArgumentParser(
        description="Find leftover source files and build manifests for an old language."
    )
    parser.add_argument("repo", nargs="?", default=".", help="repository directory")
    parser.add_argument(
        "-l", "--language", action="append", default=[],
        help="source language to scan for; repeat or comma-separate (for example: java)",
    )
    parser.add_argument(
        "--ext", action="append", default=[],
        help="additional source file extension to flag (for example: .foo)",
    )
    parser.add_argument(
        "--exclude", action="append", default=[],
        help="extra directory name or glob to skip (repeatable)",
    )
    parser.add_argument(
        "--no-default-excludes", action="store_true",
        help="scan generated directories such as build/, target/, and node_modules/",
    )
    parser.add_argument("--json", action="store_true", help="emit JSON output")
    parser.add_argument(
        "--list-languages", action="store_true", help="show supported language names"
    )
    return parser.parse_args()


def normalize_languages(raw_languages):
    languages = []
    for value in raw_languages:
        for part in value.split(","):
            name = part.strip().lower()
            if name and name not in languages:
                languages.append(name)
    return languages


def normalize_extensions(raw_extensions):
    extensions = []
    for value in raw_extensions:
        for part in value.split(","):
            extension = part.strip().lower()
            if not extension:
                continue
            if not extension.startswith("."):
                extension = "." + extension
            if extension not in extensions:
                extensions.append(extension)
    return extensions


def collect_rules(languages, extra_extensions):
    if not languages and not extra_extensions:
        raise ValueError("provide at least one --language or --ext value")

    extensions = set(extra_extensions)
    manifests = set()
    labels = {}

    for language in languages:
        if language not in LANGUAGE_RULES:
            supported = ", ".join(sorted(LANGUAGE_RULES))
            raise ValueError(
                f"unsupported language '{language}'. Supported: {supported}. "
                "Use --ext for a custom extension."
            )
        language_extensions, language_manifests = LANGUAGE_RULES[language]
        for extension in language_extensions:
            extension = extension.lower()
            extensions.add(extension)
            labels.setdefault(extension, language)
        manifests.update(language_manifests)

    return extensions, manifests, labels


def is_excluded(directory_name, extra_excludes, use_defaults):
    if use_defaults and directory_name in DEFAULT_EXCLUDE_DIRS:
        return True
    return any(
        fnmatch.fnmatch(directory_name, pattern) for pattern in extra_excludes
    )


def scan(root, extensions, manifests, labels, extra_excludes, use_defaults):
    source_files = []
    manifest_files = []
    seen = set()

    for current_dir, dir_names, file_names in os.walk(root):
        dir_names[:] = sorted(
            name for name in dir_names
            if not is_excluded(name, extra_excludes, use_defaults)
        )

        for file_name in sorted(file_names):
            full_path = Path(current_dir) / file_name
            if full_path.is_symlink():
                continue
            relative_path = full_path.relative_to(root).as_posix()
            suffix = full_path.suffix.lower()

            is_manifest = any(
                fnmatch.fnmatch(file_name, pattern) or
                fnmatch.fnmatch(file_name.lower(), pattern.lower())
                for pattern in manifests
            )
            is_source = bool(suffix) and suffix in extensions

            if not is_source and not is_manifest:
                continue
            if relative_path in seen:
                continue
            seen.add(relative_path)

            if is_source:
                language = labels.get(suffix, "custom")
                source_files.append((relative_path, language))

            if is_manifest:
                manifest_files.append(relative_path)

    return (
        [item[0] for item in source_files],
        sorted(set(manifest_files)),
        {path: language for path, language in source_files},
    )


def print_text(root, source_files, manifest_files, source_labels):
    total = len(source_files) + len(manifest_files)
    if total == 0:
        print(f"No legacy source files or build manifests found in {root}")
        return

    print(f"Found {total} legacy file(s) in {root}:")

    by_language = {}
    for path in source_files:
        by_language.setdefault(source_labels[path], []).append(path)

    for language in sorted(by_language):
        print(f"\n{language} source ({len(by_language[language])}):")
        for path in by_language[language]:
            print(f"  {path}")

    if manifest_files:
        print(f"\nbuild manifests ({len(manifest_files)}):")
        for path in manifest_files:
            print(f"  {path}")

    print("\nRemove these leftovers, or pass --exclude for intentional references.")


def main():
    args = parse_args()

    if args.list_languages:
        print("\n".join(sorted(LANGUAGE_RULES)))
        return 0

    try:
        languages = normalize_languages(args.language)
        extra_extensions = normalize_extensions(args.ext)
        extensions, manifests, labels = collect_rules(languages, extra_extensions)
    except ValueError as error:
        print(f"error: {error}", file=sys.stderr)
        return 2

    root = Path(args.repo)
    if not root.is_dir():
        print(f"error: repository directory not found: {root}", file=sys.stderr)
        return 2
    root = root.resolve()

    source_files, manifest_files, source_labels = scan(
        root,
        extensions,
        manifests,
        labels,
        [part for value in args.exclude for part in value.split(",") if part],
        not args.no_default_excludes,
    )

    if args.json:
        payload = {
            "root": str(root),
            "languages": languages,
            "extensions": sorted(extensions),
            "source_files": source_files,
            "manifest_files": manifest_files,
            "total": len(source_files) + len(manifest_files),
        }
        print(json.dumps(payload, indent=2))
    else:
        print_text(root, source_files, manifest_files, source_labels)

    return 1 if source_files or manifest_files else 0


if __name__ == "__main__":
    sys.exit(main())

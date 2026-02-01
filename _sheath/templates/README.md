# Code Generation Templates (Minijinja)

This directory contains Minijinja templates used by the `protoc-gen-nix` plugin (or Python wrapper) to generate idiomatic Nix code.

## Purpose
Templates are used to bridge the typed world of Protobuf to the untyped world of Nix, allowing for fast-evaluating, boilerplate-heavy Nix modules to be generated automatically.

#!/usr/bin/env bash
set -e

BAD_HTTP=$(grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart || true)
if [ -n "$BAD_HTTP" ]; then
  echo "Layer violation (package:http):"
  echo "$BAD_HTTP"
  exit 1
fi

BAD_UI=$(grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api || true)
if [ -n "$BAD_UI" ]; then
  echo "Layer violation (package:flutter/material):"
  echo "$BAD_UI"
  exit 1
fi
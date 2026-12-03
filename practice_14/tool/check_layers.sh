#!/bin/sh
# The layer rule. Prints NOTHING when the layers are right.
# Run before every commit:  sh tool/check_layers.sh
cd "$(dirname "$0")/.." || exit 1

# 1. package:http only in core/api and *_repository.dart
grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart

# 2. package:flutter/material never in a model, a repository or core/api
grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api

# 3. HttpUserRepository is constructed only in main.dart
grep -rn "HttpUserRepository(" lib/ | grep -v -e "^lib/main.dart" -e "http_user_repository.dart"

# 4. (Practice 14) fromEnvironment only in lib/core/env.dart
grep -rn "fromEnvironment" lib/ | grep -v "^lib/core/env.dart"

exit 0

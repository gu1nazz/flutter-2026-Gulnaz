#!/bin/sh
# The layer rule. Prints NOTHING when the layers are right.
# Run before every commit:  sh tool/check_layers.sh
cd "$(dirname "$0")/.." || exit 1

# 1. package:http only in core/api and *_repository.dart
grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart

# 2. package:flutter/material never in a model, a repository or core/api
grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api

# 3. Http…Repository is constructed only in main.dart (the composition root)
grep -rnE "Http[A-Za-z]+Repository\(" lib/ | grep -v -e "^lib/main.dart" -e "_repository.dart"

# 4. fromEnvironment only in lib/core/env.dart
grep -rn "fromEnvironment" lib/ | grep -v "^lib/core/env.dart"

# 5. no print(), no empty catch
grep -rnE "(^|[^a-zA-Z_.])print\(" lib/
grep -rnE "catch \([a-z_]+\) \{\s*\}" lib/

# 6. no utils.dart
find lib -name "utils.dart"

exit 0

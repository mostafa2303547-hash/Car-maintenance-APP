# common-passwords.txt

Common leaked passwords that sign up refuses (task 2.3).

- Source: SecLists, `Passwords/Common-Credentials/10k-most-common.txt`
  (https://github.com/danielmiessler/SecLists), MIT licence,
  Copyright (c) 2018 Daniel Miessler.
- Kept only the entries of 8 or more characters (shorter ones already fail
  the minimum length), in lowercase, sorted, without duplicates: 2,087 lines.
- The app checks a new password against it ignoring case.

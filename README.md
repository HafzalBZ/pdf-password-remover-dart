# PDF Password Remover for Dart

By HafzalBZ. Call `decryptPdf` with a local PDF path or file handle and its password.
It returns the unlocked PDF as bytes. Use it only with documents you are authorized to decrypt.

This build includes standalone QPDF executables for Linux ARM64 and x86-64.
The macOS bundles include QPDF and its adjacent dylib for Apple Silicon and
Intel. The macOS smoke test has been run on Apple Silicon.
The package launches its bundled engine and passes passwords through standard
input. Passwords containing carriage returns, line feeds, or NUL are rejected.
The optional Docker checks run without a system QPDF installation.

Pass the password obtained from your caller:

```dart
final unlocked = await decryptPdf(File('protected.pdf'), password);
```

Run the optional container checks:

```sh
docker build --platform linux/arm64 -t pdf-password-remover-dart .
docker run --rm --network none pdf-password-remover-dart
```

For the x86-64 checks, use `--platform linux/amd64` on both Docker commands.

The Windows x86-64 bundle includes QPDF and its adjacent DLLs. On Windows,
run `pwsh -File test-windows.ps1` with PowerShell 7.4+ and the language toolchain installed.
Native Windows validation is pending.

Run the macOS checks directly on the host:

```sh
dart pub get --offline && sh test.sh
```

Rebuild the bundled engine:

```sh
docker build --platform linux/arm64 -f Dockerfile.qpdf --output type=local,dest=lib/src/engine .
```

The engine directory records the upstream release and binary checksum.
For x86-64, export with `--platform linux/amd64` into a separate directory
and copy its `qpdf` executable into the engine directory as `qpdf-x86_64`.

[Browser edition](https://hafzalbz.github.io/pdf-password-remover/)

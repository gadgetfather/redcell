# Contributing

Thanks for helping. For anything larger than a fix, open an issue first so we can agree on the approach.

## Set up

Follow [Build it](README.md#build-it). Then:

```sh
blood test calc      # the engine, in seconds
blood test           # everything
blood check && blood lint
```

[docs/architecture.md](docs/architecture.md) explains the layout and the main ideas.

## Pull requests

- Keep each one about a single change, and say why it is needed.
- Add a test that fails without your change.
- If you change recalculation, storage or references, run `sh bench/guard.sh` on Linux, or `blood run --release bench.main` before and after, and include the results. Every change is compared with the last release on GitHub, and one that takes over 10% more work fails. If that is worth it, say why in `bench/allowed.txt`.
- Add a line to [CHANGELOG.md](CHANGELOG.md) if someone using Redcell would notice.

## Add a function

1. Add a variant to `Func` and a row to `FUNCTIONS` in `calc/parse.blood`.
2. Add its case to `call` in `calc/eval.blood`.
3. Add cases to `calc/eval_tests.blood`, including a wrong argument. Match Excel's result; where you can't, say so in a comment.

By contributing, you agree that your work is under the [MIT license](LICENSE), and to follow the
[code of conduct](CODE_OF_CONDUCT.md).

# algo-forge

DSA practice log in C++20: the **NeetCode 150**, solved on LeetCode and organised by pattern, with complexity notes and local test harnesses. Built while preparing for SWE interviews as a DigiPen (SIT) RTIS student.

**Progress: see [PROGRESS.md](PROGRESS.md)**

## Resources

- [NeetCode 150 course (YouTube)](https://www.youtube.com/watch?v=T0u5nwSA0w0)
- [NeetCode practice list + roadmap](https://neetcode.io/practice) - also has free versions of the 7 LeetCode-premium problems
- [LeetCode](https://leetcode.com/) - where solutions get submitted

## Layout

```
algo-forge/
├── PROGRESS.md            # generated tracker for all 150 problems
├── data/neetcode150.csv   # the problem list (id, title, slug, category, difficulty)
├── include/lc.hpp         # LeetCode env (std headers, ListNode, TreeNode) + test helpers
├── templates/             # starting solution.cpp + NOTES.md for each problem
├── forge.cmd              # launches the interactive menu (scripts/forge.ps1)
├── scripts/
│   ├── forge.ps1          # menu: number -> create, open in VS Code, build, test
│   ├── new.ps1            # create a problem folder
│   ├── run.ps1            # build + run a problem's local tests
│   └── progress.ps1       # regenerate PROGRESS.md
└── problems/
    └── 01-arrays-hashing/
        └── 0217-contains-duplicate/
            ├── solution.cpp
            └── NOTES.md
```

Categories follow the NeetCode roadmap order: Arrays & Hashing → Two Pointers → Sliding Window → Stack → Binary Search → Linked List → Trees → Tries → Heap → Backtracking → Graphs → Advanced Graphs → 1-D DP → 2-D DP → Greedy → Intervals → Math & Geometry → Bit Manipulation.

## Quick start: the menu

```powershell
.\forge          # open the menu
.\forge 242      # jump straight to problem 242
```

Type a problem number and the menu creates its folder if needed, opens `solution.cpp` in VS Code, builds it and runs the tests. Then:

| Key | Does |
|---|---|
| `<number>` | Open + build + test that problem |
| Enter | Open the next unfinished problem (NeetCode order) |
| `r` | Rebuild and rerun the current problem's tests (use this while coding) |
| `l` | Open the problem's LeetCode page in the browser |
| `p` | Regenerate PROGRESS.md |
| `q` | Quit |

## Workflow (per problem)

```powershell
.\scripts\new.ps1 217        # 1. create the folder from templates
```

2. Open the problem on LeetCode (link is printed). Read it and think about it **before** coding.
3. Paste LeetCode's method signature into `solution.cpp`, and turn the examples into checks in `main()`:
   ```cpp
   check("example 1", s.containsDuplicate(v1), true);
   ```
4. Solve it, then run the local tests:
   ```powershell
   .\scripts\run.ps1 217
   ```
5. Submit the `class Solution` block on LeetCode.
6. Stuck for ~25-30 min? Watch the NeetCode video for that problem, then close it and write the solution yourself.
7. Fill in `NOTES.md` and set **Status** to `solved` (no help needed) or `revisit` (needed help, so redo it in a few days).
8. Update the tracker and commit:
   ```powershell
   .\scripts\progress.ps1
   git add -A; git commit -m "solve(217): contains duplicate"
   ```

### Test helpers (`lc.hpp`)

| Helper | Use |
|---|---|
| `check(name, actual, expected)` | Exact comparison; prints the expected and actual values on failure |
| `checkAnyOrder(name, actual, expected)` | Ignores the outer vector's order ("return in any order") |
| `makeList({1,2,3})` / `toVector(head)` | Build / flatten a linked list |
| `makeTree({3,9,20,null,null,15,7})` / `toLevelOrder(root)` | Build / flatten a tree in LeetCode's format |
| `summary()` | Prints `N/M passed`; return it from `main` |

### Debugging in Visual Studio

Open the repo folder in Visual Studio 2022 (**File → Open → Folder**). It reads `CMakeLists.txt`, and each problem shows up as a target named `p0217` and so on. Choose it as the startup item and press F5 to debug with breakpoints.

## Requirements

- Visual Studio 2022 (MSVC) with the "Desktop development with C++" workload
- CMake 3.20+

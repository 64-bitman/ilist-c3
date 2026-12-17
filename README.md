# Intrusive linked list in C3

This library contains an implementation of an intrusive linked list, using a
`container_of` design. I used `libwayland`'s `wl_list` as a reference.

# Getting started

Add the library to the `lib/` directory in your project. For example, as a git
submodule:
```
git submodule add https://github.com/64-bitman/ilist-c3.git lib/ilist.c3l
```

Then update your `project.json`:
```json
"dependency-search-paths": [ "lib" ],
"dependencies": [ "ilist" ]
```

Then add `import ilist;` to use the library.

# Running tests

Use the existing `c3c` testing infrastructure:
```
c3c test
```

# Example

See `test/test_ilist.c3` for usage of this library.

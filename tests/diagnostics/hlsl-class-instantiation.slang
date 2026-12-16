//TEST:SIMPLE_EX: -lang hlsl tests/diagnostics/hlsl-class-instantiation.slang -target spirv -no-codegen

// Historically a regression test for #10305: instantiating an HLSL `class`
// type used to crash with a segfault (or an "unimplemented case in type
// layout" assertion in debug builds) because `_createTypeLayout` had no
// handler for `ClassDecl`, and layout of a `ClassDecl` was then turned into
// an error instead.
//
// An HLSL `class` now parses as an `HLSLClassDecl`, which derives from
// `StructDecl`, so the instantiation below type-checks and lays out like an
// equivalent `struct`, and this must compile cleanly.

class X { int a; };
uniform X x;

//TEST:SIMPLE_EX: -lang hlsl tests/diagnostics/hlsl-class-instantiation.slang -target spirv -no-codegen

// An HLSL `class` parses as an `HLSLClassDecl`, which derives from
// `StructDecl`, so the instantiation below type-checks and lays out like an
// equivalent `struct`, and this must compile cleanly.

class X { int a; };
uniform X x;

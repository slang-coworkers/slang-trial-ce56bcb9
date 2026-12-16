//TEST(compute):COMPARE_COMPUTE(filecheck-buffer=BUF):-cpu -source-language hlsl -entry computeMain -output-using-type
//TEST:SIMPLE_EX(filecheck=CHECK): -lang hlsl tests/hlsl/class-as-value-type.slang -target spirv -emit-spirv-directly -entry computeMain -stage compute

// An HLSL `class` declares a value type, like `struct`: values have
// independent storage, copy by value, and flow through function
// parameters, returns, and buffer element types. Slang-dialect `class`
// remains a reference type (see tests/language-feature/types/class-must-use-new.slang).

//TEST_INPUT:ubuffer(data=[0 0 0 0 0 0 0 0], stride=4):out,name outputBuffer
//TEST_INPUT:set inBuffer = ubuffer(data=[5 6 0 0], stride=4)
RWStructuredBuffer<int> outputBuffer;
StructuredBuffer<Value> inBuffer;

class Value { int x; };

// A parameter of class type receives an independent copy: mutating it must
// not be visible to the caller.
int addTen(Value v)
{
    v.x += 10;
    return v.x;
}

Value makeValue(int x)
{
    Value v = { x };
    return v;
}

[shader("compute")]
[numthreads(1, 1, 1)]
void computeMain()
{
    // A class value is constructed with an initializer list, like a struct.
    Value original = { 1 };

    // Copies have independent storage: writing the copy leaves the original.
    Value copy = original;
    copy.x = 2;
    outputBuffer[0] = original.x;
    outputBuffer[1] = copy.x;

    // Class values pass and return by value through functions.
    outputBuffer[2] = makeValue(7).x;
    Value arg = { 3 };
    outputBuffer[3] = addTen(arg);
    outputBuffer[4] = arg.x;

    // Buffer element use behaves like an equivalent struct type.
    Value fromBuffer = inBuffer[0];
    fromBuffer.x += 1;
    outputBuffer[5] = fromBuffer.x;
    outputBuffer[6] = inBuffer[0].x;

    // BUF: 1
    // BUF-NEXT: 2
    // BUF-NEXT: 7
    // BUF-NEXT: 13
    // BUF-NEXT: 3
    // BUF-NEXT: 6
    // BUF-NEXT: 5

    // The class type lowers as an ordinary struct value type.
    // CHECK: OpTypeStruct %int
}

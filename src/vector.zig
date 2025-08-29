const Handler = *const fn () callconv(.C) void;

// These two are the default empty implementations for exception handlers
export fn blockingHandler() void {
    while (true) {}
}

export fn nullHandler() void {}

// This comes from the linker script and represents the initial stack pointer address.
// Not a function, but pretend it is to suppress type error
extern fn _stack() void;

// These are the exception handlers, which are weakly linked to the default handlers
// in the linker script
extern fn resetHandler() void;
extern fn nmiHandler() void;
extern fn hardFaultHandler() void;
extern fn memoryManagementFaultHandler() void;
extern fn busFaultHandler() void;
extern fn usageFaultHandler() void;
extern fn svCallHandler() void;
extern fn debugMonitorHandler() void;
extern fn pendSVHandler() void;
extern fn sysTickHandler() void;

// The vector table
export const vector_table linksection(".vectors") = [_]Handler{
    @ptrCast(&_stack),
    resetHandler, // Reset
    nmiHandler, // NMI
    hardFaultHandler, // Hard fault
    memoryManagementFaultHandler, // Memory management fault
    busFaultHandler, // Bus fault
    usageFaultHandler, // Usage fault
    // @ptrFromInt(0),
    // @ptrFromInt(0),
    // @ptrFromInt(0),
    // @ptrFromInt(0),
    svCallHandler, // SVCall
    debugMonitorHandler, // Debug monitor
    // @ptrFromInt(0),
    pendSVHandler, // PendSV
    sysTickHandler, // SysTick
};

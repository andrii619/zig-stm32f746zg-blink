const Handler = ?*const fn () callconv(.C) void;

// These two are the default empty implementations for exception handlers
export fn blockingHandler() callconv(.c) void {
    while (true) {}
}

export fn nullHandler() callconv(.c) void {}

// This comes from the linker script and represents the initial stack pointer address.
// Not a function, but pretend it is to suppress type error
extern fn _stack() callconv(.naked) noreturn;

// These are the exception handlers, which are weakly linked to the default handlers
// in the linker script
extern fn resetHandler() callconv(.c) void;
extern fn nmiHandler() callconv(.c) void;
extern fn hardFaultHandler() callconv(.c) void;
extern fn memoryManagementFaultHandler() callconv(.c) void;
extern fn busFaultHandler() callconv(.c) void;
extern fn usageFaultHandler() callconv(.c) void;
extern fn svCallHandler() callconv(.c) void;
extern fn debugMonitorHandler() callconv(.c) void;
extern fn pendSVHandler() callconv(.c) void;
extern fn sysTickHandler() callconv(.c) void;

// The vector table
export const vector_table linksection(".vectors") = [_]Handler{
    @ptrCast(&_stack),
    resetHandler, // Reset
    nmiHandler, // NMI
    hardFaultHandler, // Hard fault
    memoryManagementFaultHandler, // Memory management fault
    busFaultHandler, // Bus fault
    usageFaultHandler, // Usage fault
    null,
    null,
    null,
    null,
    svCallHandler, // SVCall
    debugMonitorHandler, // Debug monitor
    // @ptrFromInt(0),
    null,
    pendSVHandler, // PendSV
    sysTickHandler, // SysTick
};

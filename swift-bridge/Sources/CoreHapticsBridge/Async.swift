import CoreHaptics
import Foundation

private func completeEngineOperation(
    _ error: Error?,
    retaining engineBox: EngineBox,
    _ cb: @convention(c) (UnsafeRawPointer?, UnsafePointer<CChar>?, UnsafeMutableRawPointer?) -> Void,
    _ ctx: UnsafeMutableRawPointer?
) {
    withExtendedLifetime(engineBox) {
        if let error {
            let errorDesc = (error as NSError).localizedDescription
            errorDesc.withCString { cb(nil, $0, ctx) }
        } else {
            cb(nil, nil, ctx)
        }
    }
}

// Async thunk for CHHapticEngine.start()
// Callback signature: (result: *const c_void, error: *const i8, ctx: *mut c_void) -> Void
// For this operation we don't return a result, so result is always NULL.
@_cdecl("chrs_engine_start_async")
public func chrs_engine_start_async(
    _ rawEngine: UnsafeMutableRawPointer?,
    cb: @escaping @convention(c) (UnsafeRawPointer?, UnsafePointer<CChar>?, UnsafeMutableRawPointer?) -> Void,
    ctx: UnsafeMutableRawPointer?
) {
    let engineBox = chrsEngineBox(rawEngine)
    engineBox.engine.start { error in
        completeEngineOperation(error, retaining: engineBox, cb, ctx)
    }
}

// Async thunk for CHHapticEngine.stop()
// Callback signature: (result: *const c_void, error: *const i8, ctx: *mut c_void) -> Void
// For this operation we don't return a result, so result is always NULL.
@_cdecl("chrs_engine_stop_async")
public func chrs_engine_stop_async(
    _ rawEngine: UnsafeMutableRawPointer?,
    cb: @escaping @convention(c) (UnsafeRawPointer?, UnsafePointer<CChar>?, UnsafeMutableRawPointer?) -> Void,
    ctx: UnsafeMutableRawPointer?
) {
    let engineBox = chrsEngineBox(rawEngine)
    engineBox.engine.stop { error in
        completeEngineOperation(error, retaining: engineBox, cb, ctx)
    }
}


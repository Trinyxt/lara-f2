/* UAT reachability harness bridge (Objective-C side). The harness itself is plain C under
 * kexploit/harness/ and reaches the kernel through the same libkrw the exploit sets up. Nothing
 * is written to storage: arguments and the optional TCP sink are passed in memory from the UI
 * or from the process command line. */
#ifndef UATPROBE_BRIDGE_H
#define UATPROBE_BRIDGE_H

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/* -uatprobe CLI form: returns the harness argument string after the token, or nil. */
NSString * _Nullable lara_uatprobe_args_from_cli(NSArray<NSString *> *arguments);

/* Runs one harness invocation synchronously. args is the harness command line without argv[0];
 * sink is "tcp:<host>:<port>" or nil. Returns the harness status (0 ok, 2 carrier init,
 * 64 usage). Call from a worker queue: -m cycle blocks and may sleep in its sampler. */
int32_t lara_uatprobe_run_args(NSString * _Nullable args, NSString * _Nullable sink);

NS_ASSUME_NONNULL_END
#endif

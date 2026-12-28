/* uatprobe_bridge.m — Objective-C entry for the UAT reachability harness embedded in lara.
 *
 * The harness reaches the kernel through lara's libkrw (kread_buf / kwrite_buf / kslide), the
 * same primitive the "Run Exploit" button produces. Two ways in:
 *   - CLI: launch the app with "-uatprobe" followed by harness args, e.g.
 *       -uatprobe -m model --iters 20 --sink=tcp:192.168.1.20:9300
 *     Forwarded to hp_uatprobe_run() after the carrier callback fires.
 *   - UI:  the "UAT Probe" section in ContentView calls lara_uatprobe_run_args with one of the
 *     fixed mode strings and the sink typed in the field.
 * Nothing is persisted: no files, no plists.
 */
#import "uatprobe_bridge.h"

#include "kexploit/harness/hp_entry.h"

NSString * _Nullable lara_uatprobe_args_from_cli(NSArray<NSString *> *arguments)
{
    NSUInteger idx = [arguments indexOfObject:@"-uatprobe"];
    if (idx == NSNotFound) return nil;
    if (idx + 1 >= arguments.count) return @"-m sanity";
    NSArray<NSString *> *rest = [arguments subarrayWithRange:
                                 NSMakeRange(idx + 1, arguments.count - idx - 1)];
    return [rest componentsJoinedByString:@" "];
}

int32_t lara_uatprobe_run_args(NSString * _Nullable args, NSString * _Nullable sink)
{
    NSMutableString *full = [NSMutableString string];
    if (args.length > 0) [full appendString:args];
    else [full appendString:[NSString stringWithUTF8String:hp_uatprobe_default_args()]];
    NSString *clean = [sink stringByTrimmingCharactersInSet:
                       [NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (clean.length > 0 && ![full containsString:@"--sink"]) {
        [full appendFormat:@" --sink=%@", clean];
    }
    return (int32_t)hp_uatprobe_run(full.UTF8String);
}

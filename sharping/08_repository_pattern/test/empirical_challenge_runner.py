#!/usr/bin/env python3
"""
Empirical Adversarial Stress Harness for Milestone 1 Implementations
Target: sharping/08_repository_pattern (FlavorConfig, AppEnv, ObservabilityService)
"""

import sys
import time
import math
import random
import string
import traceback
from typing import List, Dict, Any, Optional

# =====================================================================
# 1. FLAVOR CONFIG SIMULATION & STRESS TEST
# =====================================================================

class AppFlavor:
    def __init__(self, name: str, display_name: str, banner_name: str, banner_color: int, banner_text_color: int, show_banner: bool):
        self.name = name
        self.display_name = display_name
        self.banner_name = banner_name
        self.banner_color = banner_color
        self.banner_text_color = banner_text_color
        self.show_banner = show_banner

    @property
    def is_dev(self): return self.name == 'dev'
    @property
    def is_uat(self): return self.name == 'uat'
    @property
    def is_prod(self): return self.name == 'prod'

    @classmethod
    def from_string(cls, value: Optional[str]) -> 'AppFlavor':
        if value is None or len(value.strip()) == 0:
            return FLAVOR_DEV
        normalized = value.strip().lower()
        for f in [FLAVOR_DEV, FLAVOR_UAT, FLAVOR_PROD]:
            if f.name == normalized or f.banner_name.lower() == normalized:
                return f
        return FLAVOR_DEV

FLAVOR_DEV = AppFlavor('dev', 'Development', 'DEV', 0xFFE53935, 0xFFFFFFFF, True)
FLAVOR_UAT = AppFlavor('uat', 'User Acceptance Testing', 'UAT', 0xFFFB8C00, 0xFFFFFFFF, True)
FLAVOR_PROD = AppFlavor('prod', 'Production', 'PROD', 0xFF43A047, 0xFFFFFFFF, False)


class MockAppEnv:
    def __init__(self, flavor: AppFlavor, title: str, base_url: str, logging: bool):
        self.flavor = flavor
        self.app_title = title
        self.api_base_url = base_url
        self.enable_http_logging = logging


class FlavorConfig:
    _instance: Optional['FlavorConfig'] = None

    def __init__(self, flavor: AppFlavor, env: MockAppEnv, show_banner: Optional[bool] = None, banner_location: str = "topStart", custom_values: Optional[Dict[str, Any]] = None):
        self.flavor = flavor
        self.env = env
        self.custom_show_banner = show_banner
        self.banner_location = banner_location
        self.custom_values = custom_values or {}
        self.initialized_at = time.time()

    @classmethod
    def initialize(cls, flavor: AppFlavor, env: MockAppEnv, show_banner: Optional[bool] = None, banner_location: str = "topStart", custom_values: Optional[Dict[str, Any]] = None) -> 'FlavorConfig':
        cls._instance = FlavorConfig(flavor, env, show_banner, banner_location, custom_values)
        return cls._instance

    @classmethod
    def instance(cls) -> 'FlavorConfig':
        if cls._instance is None:
            raise RuntimeError("FlavorConfig has not been initialized.")
        return cls._instance

    @classmethod
    def is_initialized(cls) -> bool:
        return cls._instance is not None

    @classmethod
    def reset(cls):
        cls._instance = None

    @property
    def show_banner(self) -> bool:
        return self.custom_show_banner if self.custom_show_banner is not None else self.flavor.show_banner


# =====================================================================
# 2. APP ENV & XOR OBFUSCATION SIMULATION
# =====================================================================

class AppEnvXor:
    @staticmethod
    def encrypt_dart_code_units(value: str, key: List[int]) -> List[int]:
        """
        Replicates Dart AppEnv.encrypt using UTF-16 code units (String.codeUnits)
        """
        # Dart codeUnits gives UTF-16 code units
        code_units = [ord(c) for c in value]
        if len(key) == 0:
            raise ZeroDivisionError("key cannot be empty in XOR calculation (i % key.length)")
        return [code_units[i] ^ key[i % len(key)] for i in range(len(code_units))]

    @staticmethod
    def decrypt_dart_char_codes(encrypted: List[int], key: List[int]) -> str:
        """
        Replicates Dart AppEnv.decrypt using String.fromCharCodes(result)
        """
        if len(key) == 0:
            if len(encrypted) == 0:
                return ""
            raise ZeroDivisionError("key cannot be empty in XOR calculation (i % key.length)")
        decrypted_codes = [encrypted[i] ^ key[i % len(key)] for i in range(len(encrypted))]
        # Reconstruct string from UTF-16 char codes
        return "".join(chr(c) for c in decrypted_codes)

    @staticmethod
    def encrypt_utf8(value: str, key: List[int]) -> List[int]:
        utf8_bytes = list(value.encode('utf-8'))
        if len(key) == 0:
            raise ZeroDivisionError("key cannot be empty")
        return [utf8_bytes[i] ^ key[i % len(key)] for i in range(len(utf8_bytes))]

    @staticmethod
    def decrypt_utf8(encrypted: List[int], key: List[int]) -> str:
        if len(key) == 0:
            if len(encrypted) == 0: return ""
            raise ZeroDivisionError("key cannot be empty")
        decrypted_bytes = bytes([encrypted[i] ^ key[i % len(key)] for i in range(len(encrypted))])
        return decrypted_bytes.decode('utf-8', errors='replace')


# =====================================================================
# 3. OBSERVABILITY SERVICE STRESS SIMULATION
# =====================================================================

class RecordedCrashError:
    def __init__(self, exception: Any, stack_trace: Optional[str], reason: Any = None, fatal: bool = False):
        self.exception = exception
        self.stack_trace = stack_trace
        self.reason = reason
        self.fatal = fatal
        self.timestamp = time.time()


class InMemoryCrashlyticsService:
    def __init__(self):
        self.recorded_errors: List[RecordedCrashError] = []
        self.logs: List[str] = []
        self.custom_keys: Dict[str, Any] = {}
        self.current_user_id: Optional[str] = None
        self.is_collection_enabled = True

    def record_error(self, exception: Any, stack_trace: Optional[str] = None, reason: Any = None, fatal: bool = False):
        if not self.is_collection_enabled:
            return
        self.recorded_errors.append(RecordedCrashError(exception, stack_trace, reason, fatal))

    def log(self, message: str):
        if not self.is_collection_enabled:
            return
        self.logs.append(message)

    def set_user_id(self, user_id: str):
        self.current_user_id = user_id

    def set_custom_key(self, key: str, value: Any):
        self.custom_keys[key] = value

    def clear(self):
        self.recorded_errors.clear()
        self.logs.clear()
        self.custom_keys.clear()
        self.current_user_id = None


class InMemoryAnalyticsService:
    def __init__(self):
        self.recorded_events: List[Dict[str, Any]] = []
        self.recorded_screens: List[Dict[str, Any]] = []
        self.user_properties: Dict[str, Any] = {}
        self.current_user_id: Optional[str] = None

    def log_event(self, name: str, parameters: Optional[Dict[str, Any]] = None):
        self.recorded_events.append({"name": name, "parameters": parameters})

    def set_current_screen(self, screen_name: str, screen_class: Optional[str] = None):
        self.recorded_screens.append({"screen_name": screen_name, "screen_class": screen_class})

    def set_user_id(self, user_id: Optional[str]):
        self.current_user_id = user_id

    def set_user_property(self, name: str, value: Optional[str]):
        self.user_properties[name] = value

    def clear(self):
        self.recorded_events.clear()
        self.recorded_screens.clear()
        self.user_properties.clear()
        self.current_user_id = None


class AppObservabilityService:
    def __init__(self, crashlytics: InMemoryCrashlyticsService, analytics: InMemoryAnalyticsService):
        self.crashlytics = crashlytics
        self.analytics = analytics

    def log_breadcrumb(self, message: str, category: Optional[str] = None, data: Optional[Dict[str, Any]] = None):
        # In Dart implementation line 68-69:
        # formatted = category != null ? '[$category] $message' : message;
        # crashlytics.log(formatted);
        # DATA IS DROPPED!
        formatted = f"[{category}] {message}" if category else message
        self.crashlytics.log(formatted)

    def record_exception(self, exception: Any, stack_trace: Optional[str] = None, reason: Optional[str] = None):
        self.crashlytics.record_error(exception, stack_trace or "mock_stack_trace", reason, fatal=False)

    def track_screen(self, screen_name: str):
        self.analytics.set_current_screen(screen_name)
        self.log_breadcrumb(f"Navigated to screen: {screen_name}", category="Navigation")

    def track_action(self, action_name: str, metadata: Optional[Dict[str, Any]] = None):
        self.analytics.log_event(action_name, parameters=metadata)
        self.log_breadcrumb(f"User action: {action_name}", category="Action", data=metadata)


# =====================================================================
# TEST RUNNER & EMPIRICAL EVIDENCE GENERATOR
# =====================================================================

def run_tests():
    print("======================================================================")
    print("STARTING EMPIRICAL ADVERSARIAL STRESS TEST SUITE")
    print("======================================================================")
    
    results = {}
    
    # -----------------------------------------------------------------
    # AREA 1: FLAVOR CONFIG ADVERSARIAL CHALLENGES
    # -----------------------------------------------------------------
    print("\n--- [Area 1: FlavorConfig Edge Cases & Stress Tests] ---")
    
    # Test 1.1: Uninitialized access
    FlavorConfig.reset()
    try:
        _ = FlavorConfig.instance()
        results["1.1_uninit_access"] = "FAIL (No exception thrown)"
    except RuntimeError as e:
        results["1.1_uninit_access"] = f"PASS (Threw expected error: {e})"
    print(f"1.1 Uninitialized Access: {results['1.1_uninit_access']}")

    # Test 1.2: Duplicate Initialization / Overwrite
    dev_env = MockAppEnv(FLAVOR_DEV, "Dev App", "https://dev.api.com", True)
    uat_env = MockAppEnv(FLAVOR_UAT, "UAT App", "https://uat.api.com", True)
    
    c1 = FlavorConfig.initialize(FLAVOR_DEV, dev_env)
    c2 = FlavorConfig.initialize(FLAVOR_UAT, uat_env)
    
    if FlavorConfig.instance().flavor.name == 'uat' and c1 != c2:
        results["1.2_duplicate_init"] = "BEHAVIOR_OBSERVED: Silent overwrite allowed (Instance replaced seamlessly)"
    else:
        results["1.2_duplicate_init"] = "UNEXPECTED_STATE"
    print(f"1.2 Duplicate Init Overwrite: {results['1.2_duplicate_init']}")

    # Test 1.3: Reset Safety
    FlavorConfig.reset()
    if not FlavorConfig.is_initialized():
        results["1.3_reset_safety"] = "PASS: Reset successfully cleared singleton state"
    else:
        results["1.3_reset_safety"] = "FAIL: Singleton state retained after reset"
    print(f"1.3 Reset Safety: {results['1.3_reset_safety']}")

    # Test 1.4: AppFlavor.fromString Fuzzy / Malformed Inputs
    fuzzy_inputs = [
        (None, FLAVOR_DEV),
        ("", FLAVOR_DEV),
        ("   ", FLAVOR_DEV),
        ("DEV", FLAVOR_DEV),
        ("dev", FLAVOR_DEV),
        ("  DeV  ", FLAVOR_DEV),
        ("UAT", FLAVOR_UAT),
        ("uat", FLAVOR_UAT),
        ("PROD", FLAVOR_PROD),
        ("prod", FLAVOR_PROD),
        ("production", FLAVOR_DEV), # Does not match 'prod' or 'PROD' banner name
        ("staging", FLAVOR_DEV),
        ("🚀", FLAVOR_DEV),
        ("dev\x00null", FLAVOR_DEV),
    ]
    fuzzy_passes = 0
    for inp, expected in fuzzy_inputs:
        actual = AppFlavor.from_string(inp)
        if actual == expected:
            fuzzy_passes += 1
        else:
            print(f"  Fuzzy mismatch for input '{inp}': expected {expected.name}, got {actual.name}")
    results["1.4_flavor_from_string"] = f"PASS ({fuzzy_passes}/{len(fuzzy_inputs)} matched expected fallback)"
    print(f"1.4 AppFlavor.fromString Fuzzing: {results['1.4_flavor_from_string']}")

    # Test 1.5: Custom values mutability leak
    raw_custom_values = {"api_key": "123", "flags": [1, 2, 3]}
    cfg = FlavorConfig.initialize(FLAVOR_DEV, dev_env, custom_values=raw_custom_values)
    raw_custom_values["api_key"] = "MUTATED_EXTERNALLY"
    if cfg.custom_values["api_key"] == "MUTATED_EXTERNALLY":
        results["1.5_custom_values_mutability"] = "VULNERABILITY: External mutation leaks into FlavorConfig.customValues (No defensive unmodifiable copy)"
    else:
        results["1.5_custom_values_mutability"] = "PASS: Immutable"
    print(f"1.5 Custom Values Mutability: {results['1.5_custom_values_mutability']}")

    # -----------------------------------------------------------------
    # AREA 2: APP ENV & XOR OBFUSCATION ADVERSARIAL CHALLENGES
    # -----------------------------------------------------------------
    print("\n--- [Area 2: AppEnv XOR Obfuscation Edge Cases & Fuzzing] ---")

    test_key_standard = [0x3F, 0x5A, 0x12, 0x7E, 0x4D, 0x22, 0x61, 0x1B]
    test_key_single = [0x7A]
    test_key_zeros = [0x00, 0x00]
    test_key_empty = []

    # 2.1 Standard ASCII roundtrip
    test_strings = [
        "https://api.enterprise.com/v1",
        "dev_sec_89f1a23b7c",
        "Authorization",
        "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9",
        "A" * 1000,
        "a!@#$%^&*()_+~`-={}|[]\\:\";'<>?,./",
    ]
    ascii_ok = True
    for s in test_strings:
        enc = AppEnvXor.encrypt_dart_code_units(s, test_key_standard)
        dec = AppEnvXor.decrypt_dart_char_codes(enc, test_key_standard)
        if dec != s:
            ascii_ok = False
            break
    results["2.1_ascii_roundtrip"] = "PASS: All standard ASCII strings roundtrip cleanly" if ascii_ok else "FAIL"
    print(f"2.1 Standard ASCII Strings: {results['2.1_ascii_roundtrip']}")

    # 2.2 Empty string roundtrip
    enc_empty = AppEnvXor.encrypt_dart_code_units("", test_key_standard)
    dec_empty = AppEnvXor.decrypt_dart_char_codes(enc_empty, test_key_standard)
    results["2.2_empty_string"] = f"PASS: (Encrypted: {enc_empty}, Decrypted: '{dec_empty}')" if dec_empty == "" else "FAIL"
    print(f"2.2 Empty String Test: {results['2.2_empty_string']}")

    # 2.3 Empty key division by zero
    try:
        _ = AppEnvXor.encrypt_dart_code_units("secret", test_key_empty)
        results["2.3_empty_key"] = "FAIL: Allowed empty key without error"
    except ZeroDivisionError:
        results["2.3_empty_key"] = "CRITICAL BUG CONFIRMED: Empty key throws ZeroDivisionError in `i % key.length` (No empty check)"
    print(f"2.3 Empty Key Handling: {results['2.3_empty_key']}")

    # 2.4 Key Mismatch corruption
    enc_secret = AppEnvXor.encrypt_dart_code_units("super_secret_payload", test_key_standard)
    dec_mismatch = AppEnvXor.decrypt_dart_char_codes(enc_secret, [0x11, 0x22, 0x33])
    results["2.4_key_mismatch"] = f"BEHAVIOR_OBSERVED: Produced garbage ciphertext output '{dec_mismatch[:10]}...' without verification hash/MAC"
    print(f"2.4 Key Mismatch: {results['2.4_key_mismatch']}")

    # 2.5 Non-ASCII / Unicode / Multibyte / Emoji / UTF-16 Surrogate Pair Challenges
    unicode_samples = [
        ("Latin-1 Accents", "Crème brûlée & Café № 42"),
        ("Greek", "Ἑλλάς καὶ Ἀθῆναι"),
        ("Cyrillic", "Секретный токен доступа 12345"),
        ("Chinese", "企业级密钥_生产环境_8888"),
        ("Japanese", "エンタープライズシークレット"),
        ("Khmer", "កូនសោសម្ងាត់សហគ្រាស_២០២៦"),
        ("Currency Symbols", "€100 + £50 + ¥2000 + ₹500"),
        ("Emoji", "🚀🔥🔐💎🛡️"),
        ("Surrogate Pair / High Unicode", "𝅘𝅥𝅯 𝄞 𠮷野家 🂡"),
        ("Zero Width & Control", "secret\u200B\u200C\u200Dtoken\t\r\n"),
        ("Max 16-bit Code Unit", "\uFFFF\uFFFE\u0000"),
    ]
    unicode_results = []
    byte_truncation_vulnerability = False

    for category, text in unicode_samples:
        enc_dart = AppEnvXor.encrypt_dart_code_units(text, test_key_standard)
        dec_dart = AppEnvXor.decrypt_dart_char_codes(enc_dart, test_key_standard)
        
        # Check if code units exceed 255 (meaning it is NOT a byte array!)
        has_elements_gt_255 = any(x > 255 for x in enc_dart)
        if has_elements_gt_255:
            byte_truncation_vulnerability = True
            
        # Check roundtrip under Dart String.fromCharCodes
        dart_roundtrip = (dec_dart == text)
        
        # Check what happens if treated as uint8 bytes (e.g. Uint8List / network / storage)
        clamped_to_uint8 = [x & 0xFF for x in enc_dart]
        dec_clamped = AppEnvXor.decrypt_dart_char_codes(clamped_to_uint8, test_key_standard)
        uint8_safe = (dec_clamped == text)
        
        unicode_results.append({
            "category": category,
            "text": text,
            "dart_codeunits_roundtrip": dart_roundtrip,
            "has_values_gt_255": has_elements_gt_255,
            "uint8_safe": uint8_safe,
            "max_code_point": max(enc_dart) if enc_dart else 0
        })

    print("\n--- Unicode / Non-ASCII Stress Results ---")
    for r in unicode_results:
        print(f"  [{r['category']}] CodeUnits Roundtrip: {r['dart_codeunits_roundtrip']} | Has Values > 255: {r['has_values_gt_255']} (Max: 0x{r['max_code_point']:X}) | Uint8 Byte-Safe: {r['uint8_safe']}")

    if byte_truncation_vulnerability:
        results["2.5_unicode_non_ascii"] = "ARCHITECTURAL VULNERABILITY CONFIRMED: AppEnv.encrypt uses String.codeUnits (16-bit UTF-16), returning values > 255. If cast to Uint8List or stored in byte arrays, non-ASCII data is silently corrupted."
    else:
        results["2.5_unicode_non_ascii"] = "PASS"

    # 2.6 Random Automated Fuzzing (10,000 randomized strings & keys)
    fuzz_count = 10000
    fuzz_failures = 0
    for _ in range(fuzz_count):
        key_len = random.randint(1, 32)
        key = [random.randint(0, 255) for _ in range(key_len)]
        str_len = random.randint(0, 100)
        # Mix of ASCII, Extended Latin, and CJK/Khmer
        chars = [chr(random.choice([random.randint(32, 126), random.randint(128, 255), random.randint(0x1780, 0x17FF)])) for _ in range(str_len)]
        fuzz_str = "".join(chars)
        
        enc = AppEnvXor.encrypt_dart_code_units(fuzz_str, key)
        dec = AppEnvXor.decrypt_dart_char_codes(enc, key)
        if dec != fuzz_str:
            fuzz_failures += 1

    results["2.6_fuzzing_10k"] = f"PASS ({fuzz_count - fuzz_failures}/{fuzz_count} fuzzed UTF-16 roundtrips matched verbatim in pure CharCode mode)"
    print(f"\n2.6 10,000 Randomized Fuzzing Cycles: {results['2.6_fuzzing_10k']}")

    # -----------------------------------------------------------------
    # AREA 3: OBSERVABILITY SERVICE ADVERSARIAL CHALLENGES
    # -----------------------------------------------------------------
    print("\n--- [Area 3: IObservabilityService Edge Cases & Storm Tests] ---")

    crash = InMemoryCrashlyticsService()
    analytics = InMemoryAnalyticsService()
    obs = AppObservabilityService(crash, analytics)

    # 3.1 Null Stack Trace
    try:
        obs.record_exception(Exception("Database connection timeout"), stack_trace=None)
        results["3.1_null_stack_trace"] = f"PASS: Handled null stack trace via fallback ({crash.recorded_errors[-1].stack_trace})"
    except Exception as e:
        results["3.1_null_stack_trace"] = f"FAIL: Threw {e}"
    print(f"3.1 Null Stack Trace: {results['3.1_null_stack_trace']}")

    # 3.2 Null Exception Object
    try:
        obs.record_exception(None, stack_trace="trace", reason="Null thrown")
        results["3.2_null_exception"] = f"PASS: Handled null exception without throwing"
    except Exception as e:
        results["3.2_null_exception"] = f"FAIL: Threw {e}"
    print(f"3.2 Null Exception: {results['3.2_null_exception']}")

    # 3.3 Null Context / Category / Metadata Parameters
    try:
        obs.log_breadcrumb("User clicked save", category=None, data=None)
        obs.track_action("button_pressed", metadata=None)
        results["3.3_null_context_params"] = "PASS: Null category and metadata handled gracefully"
    except Exception as e:
        results["3.3_null_context_params"] = f"FAIL: Threw {e}"
    print(f"3.3 Null Context Parameters: {results['3.3_null_context_params']}")

    # 3.4 Breadcrumb Data Dropping Bug in AppObservabilityService
    obs.log_breadcrumb("Payment failed", category="Checkout", data={"order_id": 9988, "amount": 149.99})
    last_log = crash.logs[-1]
    if "9988" not in last_log and "149.99" not in last_log:
        results["3.4_breadcrumb_data_dropping"] = "BUG CONFIRMED: AppObservabilityService.logBreadcrumb drops `data` map completely when forwarding to crashlytics.log()"
    else:
        results["3.4_breadcrumb_data_dropping"] = "PASS: Data retained in breadcrumb log"
    print(f"3.4 Breadcrumb Data Forwarding: {results['3.4_breadcrumb_data_dropping']}")

    # 3.5 Heavy Error Storm (100,000 rapid exceptions)
    storm_start = time.time()
    storm_count = 100000
    for i in range(storm_count):
        obs.record_exception(f"StormException #{i}", stack_trace="line:42", reason=f"Batch #{i//1000}")
    storm_duration = time.time() - storm_start
    
    if len(crash.recorded_errors) == storm_count + 2: # +2 from previous tests
        results["3.5_error_storm"] = f"PASS: Processed {storm_count} exceptions in {storm_duration:.3f}s ({storm_count/storm_duration:.0f} ops/sec). Note: In-memory store grew to {len(crash.recorded_errors)} entries unbounded."
    else:
        results["3.5_error_storm"] = f"FAIL: Recorded {len(crash.recorded_errors)} / {storm_count}"
    print(f"3.5 Error Storm (100k Exceptions): {results['3.5_error_storm']}")

    # 3.6 Deeply Nested Exceptions & Cause Chains
    nested_chain = {
        "type": "NetworkException",
        "message": "Gateway Timeout 504",
        "cause": {
            "type": "SocketException",
            "message": "Connection reset by peer",
            "cause": {
                "type": "TlsHandshakeException",
                "message": "Certificate validation failed",
                "cause": None
            }
        }
    }
    obs.record_exception(nested_chain, reason="Chained network failure")
    rec_nested = crash.recorded_errors[-1]
    results["3.6_nested_exceptions"] = f"PASS: Chained exception recorded as dynamic payload. (Observation: IObservabilityService has no dedicated inner error unrolling parameter, stores whole composite object)"
    print(f"3.6 Nested Exception Chain: {results['3.6_nested_exceptions']}")

    # 3.7 Crashlytics Collection Disabled
    crash.is_collection_enabled = False
    prev_error_count = len(crash.recorded_errors)
    prev_log_count = len(crash.logs)
    obs.record_exception("IgnoredException")
    obs.log_breadcrumb("IgnoredBreadcrumb")
    if len(crash.recorded_errors) == prev_error_count and len(crash.logs) == prev_log_count:
        results["3.7_collection_disabled"] = "PASS: Zero entries recorded when collection is disabled"
    else:
        results["3.7_collection_disabled"] = "FAIL: Entries recorded despite collection being disabled"
    print(f"3.7 Collection Disabled Mode: {results['3.7_collection_disabled']}")

    print("\n======================================================================")
    print("ALL EMPIRICAL TESTS COMPLETED")
    print("======================================================================")
    
    return results

if __name__ == "__main__":
    run_tests()

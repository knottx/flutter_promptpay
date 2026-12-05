"""Independent reference values for the flutter_promptpay tests.

This script re-implements the PromptPay payload rules in Python and computes
the CRC with the standard library's binascii.crc_hqx (CRC-16/CCITT, initial
value 0xFFFF), so the expected values in test/ do not come from the Dart
encoder under test.

Run: python3 tool/reference_payloads.py
"""

import binascii


def field(tag, value):
    return f"{tag}{len(value):02d}{value}"


def payload(sub_tag, value, amount=None):
    data = (
        field("00", "01")
        + field("01", "12" if amount else "11")
        + field("29", field("00", "A000000677010111") + field(sub_tag, value))
        + field("58", "TH")
        + field("53", "764")
    )
    if amount:
        data += field("54", amount)
    data += "6304"
    return data + "%04X" % binascii.crc_hqx(data.encode("utf-8"), 0xFFFF)


CASES = [
    ("mobile 0000000000", "01", "0066000000000", None),
    ("mobile 0000000000, 150.50 THB", "01", "0066000000000", "150.50"),
    ("mobile 0000000000, 0.01 THB", "01", "0066000000000", "0.01"),
    ("mobile 0000000000, 9999999999.99 THB", "01", "0066000000000", "9999999999.99"),
    ("mobile 0123456789", "01", "0066123456789", None),
    ("national ID 0000000000001", "02", "0000000000001", None),
    ("national ID 0000000000001, 150.50 THB", "02", "0000000000001", "150.50"),
    ("e-wallet 000000000000000", "03", "000000000000000", None),
    ("e-wallet 000000000000000, 150.50 THB", "03", "000000000000000", "150.50"),
    ("e-wallet 012345678901234, 50.00 THB", "03", "012345678901234", "50.00"),
]

if __name__ == "__main__":
    print("CRC check value of '123456789':",
          "%04X" % binascii.crc_hqx(b"123456789", 0xFFFF))
    for name, sub_tag, value, amount in CASES:
        print(f"{name}: {payload(sub_tag, value, amount)}")

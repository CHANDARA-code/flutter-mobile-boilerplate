/**
 * Node.js Verification for UTF-16 / CharCode Obfuscation & Edge Cases
 */

function encrypt(value, key) {
  if (!key || key.length === 0) {
    throw new Error('Key length is zero - division by zero');
  }
  const codeUnits = [];
  for (let i = 0; i < value.length; i++) {
    codeUnits.push(value.charCodeAt(i));
  }
  return codeUnits.map((cu, i) => cu ^ key[i % key.length]);
}

function decrypt(encrypted, key) {
  if (!key || key.length === 0) {
    if (encrypted.length === 0) return '';
    throw new Error('Key length is zero - division by zero');
  }
  const decryptedCodes = encrypted.map((byte, i) => byte ^ key[i % key.length]);
  return String.fromCharCode(...decryptedCodes);
}

console.log('--- Testing Node.js UTF-16 / CharCode XOR Behavior ---');

const key = [0x3F, 0x5A, 0x12, 0x7E, 0x4D, 0x22, 0x61, 0x1B];

// Test 1: ASCII
const ascii = 'https://jsonplaceholder.typicode.com';
const encAscii = encrypt(ascii, key);
const decAscii = decrypt(encAscii, key);
console.log('ASCII Match:', decAscii === ascii);

// Test 2: Unicode & Emoji
const unicodeStr = 'Khmer: សួស្តី, Emoji: 🚀🔥, Symbol: €';
const encUnicode = encrypt(unicodeStr, key);
const decUnicode = decrypt(encUnicode, key);
console.log('Unicode Match (fromCharCodes):', decUnicode === unicodeStr);
console.log('Encrypted elements > 255 count:', encUnicode.filter(x => x > 255).length);
console.log('Sample encrypted numbers > 255:', encUnicode.filter(x => x > 255).slice(0, 5));

// Test 3: Byte-cast failure
const clamped = encUnicode.map(x => x & 0xFF);
const decClamped = decrypt(clamped, key);
console.log('Byte Clamped (Uint8) Decrypted == Original?', decClamped === unicodeStr);
console.log('Clamped Decrypted Output:', decClamped);

// Test 4: Empty Key
try {
  encrypt('test', []);
  console.log('Empty key: FAIL');
} catch (e) {
  console.log('Empty key: Threw error as expected ->', e.message);
}

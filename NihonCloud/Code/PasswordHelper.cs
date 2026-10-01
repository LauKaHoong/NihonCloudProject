using System;
using System.Security.Cryptography;

namespace NihonCloud
{
    // Hashes and checks passwords. Same format as ASP.NET Core Identity (version 3),
    // so hashes created by the database setup script work here too.
    // Layout: 0x01 | algorithm | iterations | salt length | salt | hash   (all Base64 encoded)
    public static class PasswordHelper
    {
        private const int Iterations = 100000;
        private const int SaltSize = 16;
        private const int HashSize = 32;
        private const uint Sha512 = 2;   // algorithm code used by ASP.NET Core Identity

        // Registering or changing a password
        public static string Hash(string password)
        {
            byte[] salt = new byte[SaltSize];
            using (var rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(salt);
            }
            byte[] hash = Derive(password, salt, Iterations, HashAlgorithmName.SHA512, HashSize);

            byte[] output = new byte[13 + SaltSize + HashSize];
            output[0] = 0x01;
            WriteUInt32(output, 1, Sha512);
            WriteUInt32(output, 5, Iterations);
            WriteUInt32(output, 9, SaltSize);
            Buffer.BlockCopy(salt, 0, output, 13, SaltSize);
            Buffer.BlockCopy(hash, 0, output, 13 + SaltSize, HashSize);
            return Convert.ToBase64String(output);
        }

        // Logging in: does the typed password match the stored hash?
        public static bool Verify(string password, string storedHash)
        {
            if (string.IsNullOrEmpty(password) || string.IsNullOrEmpty(storedHash)) return false;

            byte[] data;
            try { data = Convert.FromBase64String(storedHash); }
            catch (FormatException) { return false; }

            if (data.Length < 13 || data[0] != 0x01) return false;

            uint algorithmCode = ReadUInt32(data, 1);
            int iterations = (int)ReadUInt32(data, 5);
            int saltLength = (int)ReadUInt32(data, 9);
            if (saltLength < 8 || data.Length <= 13 + saltLength) return false;

            HashAlgorithmName algorithm;
            if (algorithmCode == 0) algorithm = HashAlgorithmName.SHA1;
            else if (algorithmCode == 1) algorithm = HashAlgorithmName.SHA256;
            else if (algorithmCode == 2) algorithm = HashAlgorithmName.SHA512;
            else return false;

            byte[] salt = new byte[saltLength];
            Buffer.BlockCopy(data, 13, salt, 0, saltLength);
            int hashLength = data.Length - 13 - saltLength;
            byte[] expected = new byte[hashLength];
            Buffer.BlockCopy(data, 13 + saltLength, expected, 0, hashLength);

            byte[] actual = Derive(password, salt, iterations, algorithm, hashLength);
            return SameBytes(expected, actual);
        }

        private static byte[] Derive(string password, byte[] salt, int iterations, HashAlgorithmName algorithm, int length)
        {
            using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, iterations, algorithm))
            {
                return pbkdf2.GetBytes(length);
            }
        }

        // Compares every byte, so the time taken doesn't reveal how close a guess was
        private static bool SameBytes(byte[] a, byte[] b)
        {
            if (a.Length != b.Length) return false;
            int difference = 0;
            for (int i = 0; i < a.Length; i++) difference |= a[i] ^ b[i];
            return difference == 0;
        }

        private static void WriteUInt32(byte[] buffer, int offset, uint value)
        {
            buffer[offset] = (byte)(value >> 24);
            buffer[offset + 1] = (byte)(value >> 16);
            buffer[offset + 2] = (byte)(value >> 8);
            buffer[offset + 3] = (byte)value;
        }

        private static uint ReadUInt32(byte[] buffer, int offset)
        {
            return ((uint)buffer[offset] << 24) | ((uint)buffer[offset + 1] << 16)
                 | ((uint)buffer[offset + 2] << 8) | buffer[offset + 3];
        }
    }
}
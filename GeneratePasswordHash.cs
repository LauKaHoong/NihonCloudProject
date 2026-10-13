using System;
using NihonCloud;

class Program
{
    static void Main()
    {
        // Generates the correct password hash for "admin123"
        string password = "admin123";
        string hash = PasswordHelper.Hash(password);

        Console.WriteLine("Password: " + password);
        Console.WriteLine("Hash: " + hash);
        Console.WriteLine();
        Console.WriteLine("Use this SQL to insert the admin user:");
        Console.WriteLine();
        Console.WriteLine("UPDATE Users SET PasswordHash = '" + hash + "' WHERE Username = 'admin';");
        Console.WriteLine();
        Console.ReadLine();
    }
}

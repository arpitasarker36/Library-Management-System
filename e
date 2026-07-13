using System;
using System.Collections.Generic;
using System.Linq;

class Book
{
    public int Id { get; set; }
    public string Title { get; set; } = "";
    public string Author { get; set; } = "";
    public bool IsBorrowed { get; set; }
    public string BorrowerName { get; set; } = "";
}

class Program
{
    static readonly List<Book> books = new();
    static int nextId = 1;

    static void Main()
    {
        AddDefaultBooks();

        while (true)
        {
            Console.Clear();
            ShowHeader();

            Console.ForegroundColor = ConsoleColor.Cyan;
            Console.WriteLine("  1. Add New Book");
            Console.WriteLine("  2. View All Books");
            Console.WriteLine("  3. Search Book");
            Console.WriteLine("  4. Borrow Book");
            Console.WriteLine("  5. Return Book");
            Console.WriteLine("  6. Remove Book");
            Console.WriteLine("  0. Exit");
            Console.ResetColor();

            Console.WriteLine("\n----------------------------------------");
            Console.Write("  Enter your choice: ");

            string choice = Console.ReadLine() ?? "";

            switch (choice)
            {
                case "1":
                    AddBook();
                    break;

                case "2":
                    ViewBooks();
                    break;

                case "3":
                    SearchBook();
                    break;

                case "4":
                    BorrowBook();
                    break;

                case "5":
                    ReturnBook();
                    break;

                case "6":
                    RemoveBook();
                    break;

                case "0":
                    Console.ForegroundColor = ConsoleColor.Green;
                    Console.WriteLine("\n  Thank you for using the system!");
                    Console.ResetColor();
                    return;

                default:
                    ShowMessage("Invalid choice. Please try again.", ConsoleColor.Red);
                    break;
            }
        }
    }

    static void ShowHeader()
    {
        Console.ForegroundColor = ConsoleColor.Yellow;
        Console.WriteLine("╔══════════════════════════════════════╗");
        Console.WriteLine("║      LIBRARY MANAGEMENT SYSTEM       ║");
        Console.WriteLine("╚══════════════════════════════════════╝");
        Console.ResetColor();
        Console.WriteLine();
    }

    static void AddBook()
    {
        Console.Clear();
        ShowSectionTitle("ADD NEW BOOK");

        Console.Write("Enter book title: ");
        string title = ReadRequiredInput();

        Console.Write("Enter author name: ");
        string author = ReadRequiredInput();

        books.Add(new Book
        {
            Id = nextId++,
            Title = title,
            Author = author,
            IsBorrowed = false
        });

        ShowMessage("Book added successfully!", ConsoleColor.Green);
    }

    static void ViewBooks()
    {
        Console.Clear();
        ShowSectionTitle("ALL BOOKS");

        if (books.Count == 0)
        {
            ShowMessage("No books are available.", ConsoleColor.Yellow);
            return;
        }

        PrintBooks(books);
        Pause();
    }

    static void SearchBook()
    {
        Console.Clear();
        ShowSectionTitle("SEARCH BOOK");

        Console.Write("Enter title or author name: ");
        string keyword = (Console.ReadLine() ?? "").Trim();

        List<Book> results = books
            .Where(book =>
                book.Title.Contains(keyword, StringComparison.OrdinalIgnoreCase) ||
                book.Author.Contains(keyword, StringComparison.OrdinalIgnoreCase))
            .ToList();

        if (results.Count == 0)
        {
            ShowMessage("No matching book found.", ConsoleColor.Red);
            return;
        }

        Console.WriteLine();
        PrintBooks(results);
        Pause();
    }

    static void BorrowBook()
    {
        Console.Clear();
        ShowSectionTitle("BORROW BOOK");

        PrintBooks(books);

        int id = ReadBookId();
        Book? book = books.FirstOrDefault(book => book.Id == id);

        if (book == null)
        {
            ShowMessage("Book not found.", ConsoleColor.Red);
            return;
        }

        if (book.IsBorrowed)
        {
            ShowMessage(
                $"This book is already borrowed by {book.BorrowerName}.",
                ConsoleColor.Yellow
            );
            return;
        }

        Console.Write("Enter borrower name: ");
        string borrowerName = ReadRequiredInput();

        book.IsBorrowed = true;
        book.BorrowerName = borrowerName;

        ShowMessage("Book borrowed successfully!", ConsoleColor.Green);
    }

    static void ReturnBook()
    {
        Console.Clear();
        ShowSectionTitle("RETURN BOOK");

        List<Book> borrowedBooks = books
            .Where(book => book.IsBorrowed)
            .ToList();

        if (borrowedBooks.Count == 0)
        {
            ShowMessage("No borrowed books found.", ConsoleColor.Yellow);
            return;
        }

        PrintBooks(borrowedBooks);

        int id = ReadBookId();
        Book? book = books.FirstOrDefault(book => book.Id == id);

        if (book == null)
        {
            ShowMessage("Book not found.", ConsoleColor.Red);
            return;
        }

        if (!book.IsBorrowed)
        {
            ShowMessage("This book has not been borrowed.", ConsoleColor.Yellow);
            return;
        }

        book.IsBorrowed = false;
        book.BorrowerName = "";

        ShowMessage("Book returned successfully!", ConsoleColor.Green);
    }

    static void RemoveBook()
    {
        Console.Clear();
        ShowSectionTitle("REMOVE BOOK");

        PrintBooks(books);

        int id = ReadBookId();
        Book? book = books.FirstOrDefault(book => book.Id == id);

        if (book == null)
        {
            ShowMessage("Book not found.", ConsoleColor.Red);
            return;
        }

        Console.Write($"Are you sure you want to remove \"{book.Title}\"? (y/n): ");
        string confirmation = (Console.ReadLine() ?? "").Trim().ToLower();

        if (confirmation == "y")
        {
            books.Remove(book);
            ShowMessage("Book removed successfully!", ConsoleColor.Green);
        }
        else
        {
            ShowMessage("Operation cancelled.", ConsoleColor.Yellow);
        }
    }

    static void PrintBooks(List<Book> bookList)
    {
        if (bookList.Count == 0)
        {
            Console.WriteLine("No books found.");
            return;
        }

        Console.ForegroundColor = ConsoleColor.DarkCyan;
        Console.WriteLine(
            "{0,-5} {1,-25} {2,-20} {3,-12} {4,-18}",
            "ID",
            "Title",
            "Author",
            "Status",
            "Borrower"
        );

        Console.WriteLine(new string('-', 85));
        Console.ResetColor();

        foreach (Book book in bookList)
        {
            string status = book.IsBorrowed ? "Borrowed" : "Available";
            string borrower = book.IsBorrowed ? book.BorrowerName : "-";

            Console.ForegroundColor = book.IsBorrowed
                ? ConsoleColor.Yellow
                : ConsoleColor.Green;

            Console.WriteLine(
                "{0,-5} {1,-25} {2,-20} {3,-12} {4,-18}",
                book.Id,
                Shorten(book.Title, 24),
                Shorten(book.Author, 19),
                status,
                Shorten(borrower, 17)
            );

            Console.ResetColor();
        }
    }

    static int ReadBookId()
    {
        while (true)
        {
            Console.Write("\nEnter book ID: ");

            if (int.TryParse(Console.ReadLine(), out int id) && id > 0)
            {
                return id;
            }

            Console.ForegroundColor = ConsoleColor.Red;
            Console.WriteLine("Please enter a valid book ID.");
            Console.ResetColor();
        }
    }

    static string ReadRequiredInput()
    {
        while (true)
        {
            string input = (Console.ReadLine() ?? "").Trim();

            if (!string.IsNullOrWhiteSpace(input))
            {
                return input;
            }

            Console.ForegroundColor = ConsoleColor.Red;
            Console.Write("This field cannot be empty. Enter again: ");
            Console.ResetColor();
        }
    }

    static string Shorten(string text, int maxLength)
    {
        if (text.Length <= maxLength)
        {
            return text;
        }

        return text[..(maxLength - 3)] + "...";
    }

    static void ShowSectionTitle(string title)
    {
        Console.ForegroundColor = ConsoleColor.Magenta;
        Console.WriteLine($"========== {title} ==========\n");
        Console.ResetColor();
    }

    static void ShowMessage(string message, ConsoleColor color)
    {
        Console.ForegroundColor = color;
        Console.WriteLine($"\n{message}");
        Console.ResetColor();
        Pause();
    }

    static void Pause()
    {
        Console.WriteLine("\nPress Enter to continue...");
        Console.ReadLine();
    }

    static void AddDefaultBooks()
    {
        books.Add(new Book
        {
            Id = nextId++,
            Title = "The Alchemist",
            Author = "Paulo Coelho"
        });

        books.Add(new Book
        {
            Id = nextId++,
            Title = "Clean Code",
            Author = "Robert C. Martin"
        });

        books.Add(new Book
        {
            Id = nextId++,
            Title = "Introduction to C#",
            Author = "John Sharp"
        });
    }
}

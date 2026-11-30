namespace CatalogApi.Models;

public class Product
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public decimal Price { get; set; }
    public string Category { get; set; } = string.Empty;
    public string ImageUrl { get; set; } = string.Empty;
    public double Rating { get; set; } = 4.5;
    public int StockCount { get; set; } = 50;
    public bool InStock => StockCount > 0;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

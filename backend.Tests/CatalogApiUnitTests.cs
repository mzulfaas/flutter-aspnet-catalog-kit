using CatalogApi.Controllers;
using CatalogApi.Data;
using CatalogApi.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Xunit;

namespace CatalogApi.Tests;

public class CatalogApiUnitTests
{
    private CatalogDbContext CreateInMemoryDbContext()
    {
        var options = new DbContextOptionsBuilder<CatalogDbContext>()
            .UseInMemoryDatabase(databaseName: Guid.NewGuid().ToString())
            .Options;

        var context = new CatalogDbContext(options);

        context.Products.AddRange(
            new Product
            {
                Id = 1,
                Name = "ProGasket 75",
                Description = "Custom Mechanical Keyboard",
                Price = 189.00m,
                Category = "Keyboards",
                Rating = 4.9,
                StockCount = 10
            },
            new Product
            {
                Id = 2,
                Name = "AirSlim 75",
                Description = "Low Profile Keyboard",
                Price = 115.00m,
                Category = "Keyboards",
                Rating = 4.8,
                StockCount = 5
            },
            new Product
            {
                Id = 3,
                Name = "ArmorVault 2TB",
                Description = "External SSD",
                Price = 159.99m,
                Category = "Storage",
                Rating = 4.9,
                StockCount = 20
            }
        );

        context.SaveChanges();
        return context;
    }

    [Fact]
    public async Task GetProducts_ReturnsAllProducts_WhenNoFilterApplied()
    {
        using var db = CreateInMemoryDbContext();
        var controller = new ProductsController(db);

        var result = await controller.GetProducts(search: null, category: null, sortBy: null);

        var okResult = Assert.IsType<OkObjectResult>(result.Result);
        var products = Assert.IsAssignableFrom<IEnumerable<Product>>(okResult.Value);
        Assert.Equal(3, products.Count());
    }

    [Fact]
    public async Task GetProducts_FiltersByCategoryCorrectly()
    {
        using var db = CreateInMemoryDbContext();
        var controller = new ProductsController(db);

        var result = await controller.GetProducts(search: null, category: "Storage", sortBy: null);

        var okResult = Assert.IsType<OkObjectResult>(result.Result);
        var products = Assert.IsAssignableFrom<IEnumerable<Product>>(okResult.Value);
        Assert.Single(products);
        Assert.Equal("ArmorVault 2TB", products.First().Name);
    }

    [Fact]
    public async Task CreateOrder_DeductsStock_AndCalculatesTotalAccurately()
    {
        using var db = CreateInMemoryDbContext();
        var controller = new OrdersController(db);

        var request = new CreateOrderRequest
        {
            CustomerName = "Alice Smith",
            CustomerEmail = "alice@example.com",
            ShippingAddress = "123 Market St, New York, NY",
            Items = new List<CreateOrderItemRequest>
            {
                new() { ProductId = 1, Quantity = 2 }, // 189.00 * 2 = 378.00
                new() { ProductId = 3, Quantity = 1 }  // 159.99 * 1 = 159.99 -> Total = 537.99
            }
        };

        var result = await controller.CreateOrder(request);

        var createdResult = Assert.IsType<CreatedAtActionResult>(result.Result);
        var order = Assert.IsType<Order>(createdResult.Value);

        Assert.Equal(537.99m, order.TotalAmount);
        Assert.Equal("Confirmed", order.Status);
        Assert.Equal(2, order.Items.Count);

        // Verify stock deducted in DB
        var product1 = await db.Products.FindAsync(1);
        Assert.Equal(8, product1!.StockCount); // 10 - 2 = 8
    }

    [Fact]
    public async Task CreateOrder_ReturnsBadRequest_WhenInsufficientStock()
    {
        using var db = CreateInMemoryDbContext();
        var controller = new OrdersController(db);

        var request = new CreateOrderRequest
        {
            CustomerName = "Bob",
            CustomerEmail = "bob@example.com",
            ShippingAddress = "456 Elm St",
            Items = new List<CreateOrderItemRequest>
            {
                new() { ProductId = 2, Quantity = 99 } // Stock is only 5
            }
        };

        var result = await controller.CreateOrder(request);

        Assert.IsType<BadRequestObjectResult>(result.Result);
    }
}

using CatalogApi.Data;
using CatalogApi.Models;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

// Add services
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// SQLite Database
var connectionString = builder.Configuration.GetConnectionString("DefaultConnection") ?? "Data Source=catalog.db";
builder.Services.AddDbContext<CatalogDbContext>(options =>
    options.UseSqlite(connectionString));

// CORS for Flutter (Web, Mobile, Emulator)
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});

var app = builder.Build();

// Enable Swagger in Development & Production for API inspection
app.UseSwagger();
app.UseSwaggerUI();

app.UseCors("AllowAll");
app.UseAuthorization();
app.MapControllers();

// Ensure DB created & seed sample products
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<CatalogDbContext>();
    db.Database.EnsureCreated();

    if (!db.Products.Any())
    {
        db.Products.AddRange(
            new Product
            {
                Name = "ProGasket 75 Wireless Custom Mechanical Keyboard",
                Description = "A 75% layout wireless custom mechanical keyboard with CNC aluminum chassis, double-gasket acoustic dampening, and hot-swappable switches.",
                Price = 189.00m,
                Category = "Keyboards",
                ImageUrl = "https://images.unsplash.com/photo-1595225476474-87563907a212?w=800",
                Rating = 4.9,
                StockCount = 25
            },
            new Product
            {
                Name = "AirSlim 75 Low-Profile Wireless Keyboard",
                Description = "Low-profile mechanical keyboard with low-latency 2.4G wireless, ergonomic angled feet, and custom PBT keycaps.",
                Price = 115.00m,
                Category = "Keyboards",
                ImageUrl = "https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=800",
                Rating = 4.8,
                StockCount = 40
            },
            new Product
            {
                Name = "ErgoLift Aluminum Laptop Riser",
                Description = "Sturdy one-piece aluminum stand elevating laptop screens 6 inches to natural eye level, improving posture and passive airflow thermals.",
                Price = 24.99m,
                Category = "Ergonomics",
                ImageUrl = "https://images.unsplash.com/photo-1616353071588-708dcff912e2?w=800",
                Rating = 4.7,
                StockCount = 100
            },
            new Product
            {
                Name = "GaN Pro 100W Multi-Port Fast Charger",
                Description = "Ultra-compact fast charger with 2x USB-C and 1x USB-A ports, delivering dynamic multi-device power distribution for laptops and smartphones.",
                Price = 69.99m,
                Category = "Accessories",
                ImageUrl = "https://images.unsplash.com/photo-1622445268067-124b8979b0bf?w=800",
                Rating = 4.9,
                StockCount = 60
            },
            new Product
            {
                Name = "ArmorVault 2TB Rugged External NVMe SSD",
                Description = "High-speed USB 3.2 Gen 2 portable NVMe SSD with sustained 1050 MB/s transfer speeds and durable drop-resistant silicone casing.",
                Price = 159.99m,
                Category = "Storage",
                ImageUrl = "https://images.unsplash.com/photo-1597872200969-2b65d56bd16b?w=800",
                Rating = 4.9,
                StockCount = 35
            },
            new Product
            {
                Name = "ScreenGlow Asymmetric Monitor Light Bar",
                Description = "Eye-care screen hanging lamp with zero reflective glare, stepless brightness adjustment, and 3 color temperature modes powered via USB.",
                Price = 39.99m,
                Category = "Accessories",
                ImageUrl = "https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=800",
                Rating = 4.6,
                StockCount = 80
            }
        );
        db.SaveChanges();
    }
}

app.Run();

using Microsoft.AspNetCore.Identity;
using ProiectDAW.Models;

public static class SeedData
{
    public static async Task InitializeAsync(IServiceProvider serviceProvider)
    {
        var roleManager = serviceProvider.GetRequiredService<RoleManager<IdentityRole>>();
        var userManager = serviceProvider.GetRequiredService<UserManager<ApplicationUser>>();

        foreach (var role in new[] { "Administrator", "Editor", "User" })
        {
            if (!await roleManager.RoleExistsAsync(role))
            {
                await roleManager.CreateAsync(new IdentityRole(role));
            }
        }

        await CreateDemoAccountAsync(userManager, "ADMIN", "Administrator", "Admin");
        await CreateDemoAccountAsync(userManager, "EDITOR", "Editor", "Editor");
        await CreateDemoAccountAsync(userManager, "USER", "User", "Regular");
    }

    private static async Task CreateDemoAccountAsync(
        UserManager<ApplicationUser> userManager, string account, string role, string firstName)
    {
        var email = Environment.GetEnvironmentVariable($"SEED_{account}_EMAIL");
        var password = Environment.GetEnvironmentVariable($"SEED_{account}_PASSWORD");
        if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(password) ||
            await userManager.FindByEmailAsync(email) != null)
        {
            return;
        }

        var user = new ApplicationUser
        {
            UserName = email,
            Email = email,
            EmailConfirmed = true,
            FirstName = firstName,
            LastName = "User",
            IsProfilePrivate = false
        };

        var result = await userManager.CreateAsync(user, password);
        if (result.Succeeded)
        {
            await userManager.AddToRoleAsync(user, role);
        }
    }
}

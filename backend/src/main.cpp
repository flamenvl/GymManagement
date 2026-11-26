
#include <iostream>
#include <string>

#include <httplib.h>
#include <nlohmann/json.hpp>

#include "services/user_storage.hpp"
#include "services/auth_service.hpp"
#include "routes/auth_routes.hpp"

using json = nlohmann::json;

int main()
{
    try
    {
        UserStorage userStorage(
            std::string(GMS_DATA_DIR) + "/users.json"
        );

        AuthService authService(userStorage);

        httplib::Server server;

        // Health check
        server.Get("/api/health",
            [](const httplib::Request& req,
                httplib::Response& res)
            {
                json response = {
                    { "status", "success" },
                    { "message", "Gym Management Backend is running" },
                    { "server", "C++" }
                };

                res.set_content(
                    response.dump(4),
                    "application/json"
                );
            });

        // Authentication routes
        registerAuthRoutes(server, authService);

        std::cout << "Gym Management Backend started!" << std::endl;
        std::cout << "Users storage initialized!" << std::endl;
        std::cout << "Authentication routes registered!" << std::endl;
        std::cout << "Server: http://localhost:18080" << std::endl;

        if (!server.listen("0.0.0.0", 18080))
        {
            std::cerr << "Failed to start server!" << std::endl;
            return 1;
        }
    }
    catch (const std::exception& error)
    {
        std::cerr << "Backend error: "
            << error.what() << std::endl;
        return 1;
    }

    return 0;
}

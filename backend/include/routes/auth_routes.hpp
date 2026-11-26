
#pragma once

#include <httplib.h>
#include <nlohmann/json.hpp>

#include <string>
#include <exception>

#include "services/auth_service.hpp"

using json = nlohmann::json;

inline json publicUserJson(const User& user)
{
    return {
        { "id", user.id },
        { "fullName", user.fullName },
        { "email", user.email },
        { "phoneNumber", user.phoneNumber },
        { "role", user.role }
    };
}

inline void registerAuthRoutes(
    httplib::Server& server,
    AuthService& authService)
{
    // POST /api/auth/register
    server.Post("/api/auth/register",
        [&authService](
            const httplib::Request& req,
            httplib::Response& res)
        {
            try
            {
                const json body = json::parse(req.body);

                const std::string fullName =
                    body.value("fullName", "");

                const std::string email =
                    body.value("email", "");

                const std::string phoneNumber =
                    body.value("phoneNumber", "");

                const std::string password =
                    body.value("password", "");

                const auto result = authService.registerUser(
                    fullName,
                    email,
                    phoneNumber,
                    password
                );

                json response = {
                    { "status", "success" },
                    { "message", "Account created successfully." },
                    { "token", result.token },
                    { "user", publicUserJson(result.user) }
                };

                res.status = 201;
                res.set_content(
                    response.dump(4),
                    "application/json"
                );
            }
            catch (const json::parse_error&)
            {
                res.status = 400;
                res.set_content(
                    R"({"status":"error","message":"Invalid JSON body."})",
                    "application/json"
                );
            }
            catch (const std::invalid_argument& error)
            {
                const std::string message = error.what();

                res.status =
                    message == "An account with this email already exists."
                    ? 409
                    : 400;

                json response = {
                    { "status", "error" },
                    { "message", message }
                };

                res.set_content(
                    response.dump(4),
                    "application/json"
                );
            }
            catch (const std::exception&)
            {
                res.status = 500;
                res.set_content(
                    R"({"status":"error","message":"Internal server error."})",
                    "application/json"
                );
            }
        });

    // POST /api/auth/login
    server.Post("/api/auth/login",
        [&authService](
            const httplib::Request& req,
            httplib::Response& res)
        {
            try
            {
                const json body = json::parse(req.body);

                const std::string email =
                    body.value("email", "");

                const std::string password =
                    body.value("password", "");

                const auto result = authService.login(
                    email,
                    password
                );

                json response = {
                    { "status", "success" },
                    { "message", "Login successful." },
                    { "token", result.token },
                    { "user", publicUserJson(result.user) }
                };

                res.status = 200;
                res.set_content(
                    response.dump(4),
                    "application/json"
                );
            }
            catch (const json::parse_error&)
            {
                res.status = 400;
                res.set_content(
                    R"({"status":"error","message":"Invalid JSON body."})",
                    "application/json"
                );
            }
            catch (const std::invalid_argument&)
            {
                res.status = 401;
                res.set_content(
                    R"({"status":"error","message":"Invalid email or password."})",
                    "application/json"
                );
            }
            catch (const std::exception&)
            {
                res.status = 500;
                res.set_content(
                    R"({"status":"error","message":"Internal server error."})",
                    "application/json"
                );
            }
        });
}

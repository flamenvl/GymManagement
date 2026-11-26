
#pragma once

#include <string>
#include <nlohmann/json.hpp>

struct User
{
    std::string id;
    std::string fullName;
    std::string email;
    std::string phoneNumber;
    std::string passwordHash;
    std::string role = "member";
};

inline void to_json(nlohmann::json& j, const User& user)
{
    j = nlohmann::json{
        { "id", user.id },
        { "fullName", user.fullName },
        { "email", user.email },
        { "phoneNumber", user.phoneNumber },
        { "passwordHash", user.passwordHash },
        { "role", user.role }
    };
}

inline void from_json(const nlohmann::json& j, User& user)
{
    j.at("id").get_to(user.id);
    j.at("fullName").get_to(user.fullName);
    j.at("email").get_to(user.email);
    j.at("phoneNumber").get_to(user.phoneNumber);
    j.at("passwordHash").get_to(user.passwordHash);
    j.at("role").get_to(user.role);
}


#pragma once

#include <fstream>
#include <filesystem>
#include <vector>
#include <string>
#include <algorithm>
#include <stdexcept>

#include <nlohmann/json.hpp>
#include "models/user.hpp"

class UserStorage
{
public:
    explicit UserStorage(const std::string& filePath)
        : filePath_(filePath)
    {
        const std::filesystem::path path(filePath_);
        std::filesystem::create_directories(path.parent_path());

        if (!std::filesystem::exists(path))
        {
            saveAll({});
        }
    }

    std::vector<User> getAll() const
    {
        std::ifstream file(filePath_);

        if (!file.is_open())
        {
            throw std::runtime_error("Cannot open users file.");
        }

        nlohmann::json data;
        file >> data;

        return data.get<std::vector<User>>();
    }

    bool findByEmail(const std::string& email, User& result) const
    {
        const auto users = getAll();

        for (const auto& user : users)
        {
            if (user.email == email)
            {
                result = user;
                return true;
            }
        }

        return false;
    }

    void add(const User& user)
    {
        auto users = getAll();

        const auto existing = std::find_if(
            users.begin(),
            users.end(),
            [&user](const User& current)
            {
                return current.email == user.email;
            }
        );

        if (existing != users.end())
        {
            throw std::runtime_error("Email already exists.");
        }

        users.push_back(user);
        saveAll(users);
    }

private:
    std::string filePath_;

    void saveAll(const std::vector<User>& users) const
    {
        const std::string tempPath = filePath_ + ".tmp";

        {
            std::ofstream file(tempPath, std::ios::trunc);

            if (!file.is_open())
            {
                throw std::runtime_error("Cannot write users file.");
            }

            file << nlohmann::json(users).dump(4);

            if (!file.good())
            {
                throw std::runtime_error("Failed to save users file.");
            }
        }

        std::error_code error;
        std::filesystem::rename(tempPath, filePath_, error);

        if (error)
        {
            std::filesystem::remove(filePath_, error);
            error.clear();
            std::filesystem::rename(tempPath, filePath_, error);
        }

        if (error)
        {
            throw std::runtime_error("Cannot replace users file.");
        }
    }
};

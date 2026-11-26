
#pragma once

#include <string>
#include <algorithm>
#include <random>
#include <sstream>
#include <iomanip>
#include <unordered_map>
#include <mutex>
#include <stdexcept>
#include <cctype>

#include "models/user.hpp"
#include "services/user_storage.hpp"
#include "services/password_hasher.hpp"

class AuthService
{
public:
    explicit AuthService(UserStorage& storage)
        : storage_(storage)
    {}

    struct AuthResult
    {
        User user;
        std::string token;
    };

    AuthResult registerUser(
        const std::string& fullName,
        const std::string& email,
        const std::string& phoneNumber,
        const std::string& password)
    {
        const std::string normalizedName = trim(fullName);
        const std::string normalizedEmail = normalizeEmail(email);
        const std::string normalizedPhone = trim(phoneNumber);

        if (normalizedName.empty())
            throw std::invalid_argument("Full name is required.");

        if (normalizedEmail.empty() ||
            normalizedEmail.find('@') == std::string::npos ||
            normalizedEmail.find('.') == std::string::npos)
        {
            throw std::invalid_argument("A valid email is required.");
        }

        if (password.size() < 8)
            throw std::invalid_argument(
                "Password must contain at least 8 characters.");

        if (password.size() > 128)
            throw std::invalid_argument("Password is too long.");

        if (normalizedPhone.size() > 30)
            throw std::invalid_argument("Phone number is too long.");

        std::lock_guard<std::mutex> lock(mutex_);

        User existing;

        if (storage_.findByEmail(normalizedEmail, existing))
            throw std::invalid_argument(
                "An account with this email already exists.");

        User user;
        user.id = generateId();
        user.fullName = normalizedName;
        user.email = normalizedEmail;
        user.phoneNumber = normalizedPhone;
        user.passwordHash = PasswordHasher::hashPassword(password);
        user.role = "member";

        storage_.add(user);

        return createSession(user);
    }

    AuthResult login(
        const std::string& email,
        const std::string& password)
    {
        const std::string normalizedEmail = normalizeEmail(email);

        if (normalizedEmail.empty() || password.empty())
            throw std::invalid_argument(
                "Email and password are required.");

        std::lock_guard<std::mutex> lock(mutex_);

        User user;

        if (!storage_.findByEmail(normalizedEmail, user))
            throw std::invalid_argument("Invalid email or password.");

        if (!PasswordHasher::verifyPassword(
            password, user.passwordHash))
        {
            throw std::invalid_argument("Invalid email or password.");
        }

        return createSession(user);
    }

private:
    UserStorage& storage_;

    std::unordered_map<std::string, std::string> sessions_;

    std::mutex mutex_;

    static std::string trim(const std::string& value)
    {
        const size_t start = value.find_first_not_of(" \t\r\n");

        if (start == std::string::npos)
            return "";

        const size_t end = value.find_last_not_of(" \t\r\n");

        return value.substr(start, end - start + 1);
    }

    static std::string normalizeEmail(const std::string& email)
    {
        std::string result = trim(email);

        std::transform(
            result.begin(),
            result.end(),
            result.begin(),
            [](unsigned char character)
            {
                return static_cast<char>(std::tolower(character));
            }
        );

        return result;
    }

    static std::string generateId()
    {
        static std::mutex randomMutex;
        static std::mt19937_64 generator(std::random_device{}());

        std::lock_guard<std::mutex> lock(randomMutex);

        std::ostringstream result;

        result << std::hex
            << std::setfill('0')
            << std::setw(16)
            << generator();

        return result.str();
    }

    static std::string generateToken()
    {
        static std::mutex randomMutex;
        static std::mt19937_64 generator(std::random_device{}());

        std::lock_guard<std::mutex> lock(randomMutex);

        std::ostringstream result;

        for (int i = 0; i < 4; ++i)
        {
            result << std::hex
                << std::setfill('0')
                << std::setw(16)
                << generator();
        }

        return result.str();
    }

    AuthResult createSession(const User& user)
    {
        const std::string token = generateToken();

        sessions_[token] = user.id;

        return { user, token };
    }
};

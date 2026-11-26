
#pragma once

#include <windows.h>
#include <bcrypt.h>

#include <string>
#include <vector>
#include <sstream>
#include <iomanip>
#include <stdexcept>

#pragma comment(lib, "bcrypt.lib")

class PasswordHasher
{
private:
    static constexpr ULONG ITERATIONS = 200000;
    static constexpr ULONG SALT_SIZE = 16;
    static constexpr ULONG HASH_SIZE = 32;

    static std::string toHex(
        const std::vector<unsigned char>& data)
    {
        std::ostringstream result;

        for (unsigned char byte : data)
        {
            result << std::hex
                << std::setw(2)
                << std::setfill('0')
                << static_cast<int>(byte);
        }

        return result.str();
    }

    static std::vector<unsigned char> fromHex(
        const std::string& value)
    {
        if (value.size() % 2 != 0)
            throw std::runtime_error("Invalid hash format.");

        std::vector<unsigned char> result;

        for (size_t i = 0; i < value.size(); i += 2)
        {
            unsigned int byte = 0;
            std::istringstream stream(value.substr(i, 2));
            stream >> std::hex >> byte;

            if (stream.fail())
                throw std::runtime_error("Invalid hash format.");

            result.push_back(
                static_cast<unsigned char>(byte));
        }

        return result;
    }

    static std::vector<unsigned char> deriveKey(
        const std::string& password,
        const std::vector<unsigned char>& salt,
        ULONG iterations)
    {
        BCRYPT_ALG_HANDLE algorithm = nullptr;

        NTSTATUS status = BCryptOpenAlgorithmProvider(
            &algorithm,
            BCRYPT_SHA256_ALGORITHM,
            nullptr,
            BCRYPT_ALG_HANDLE_HMAC_FLAG
        );

        if (status < 0)
            throw std::runtime_error("Cannot initialize SHA-256.");

        std::vector<unsigned char> hash(HASH_SIZE);

        status = BCryptDeriveKeyPBKDF2(
            algorithm,
            reinterpret_cast<PUCHAR>(
                const_cast<char*>(password.data())),
            static_cast<ULONG>(password.size()),
            const_cast<PUCHAR>(salt.data()),
            static_cast<ULONG>(salt.size()),
            iterations,
            hash.data(),
            HASH_SIZE,
            0
        );

        BCryptCloseAlgorithmProvider(algorithm, 0);

        if (status < 0)
            throw std::runtime_error("Password hashing failed.");

        return hash;
    }

public:
    static std::string hashPassword(
        const std::string& password)
    {
        std::vector<unsigned char> salt(SALT_SIZE);

        NTSTATUS status = BCryptGenRandom(
            nullptr,
            salt.data(),
            SALT_SIZE,
            BCRYPT_USE_SYSTEM_PREFERRED_RNG
        );

        if (status < 0)
            throw std::runtime_error("Cannot generate password salt.");

        const auto hash = deriveKey(
            password,
            salt,
            ITERATIONS
        );

        return "pbkdf2-sha256$"
            + std::to_string(ITERATIONS)
            + "$" + toHex(salt)
            + "$" + toHex(hash);
    }

    static bool verifyPassword(
        const std::string& password,
        const std::string& storedHash)
    {
        try
        {
            const size_t first = storedHash.find('$');
            const size_t second = storedHash.find('$', first + 1);
            const size_t third = storedHash.find('$', second + 1);

            if (first == std::string::npos ||
                second == std::string::npos ||
                third == std::string::npos)
                return false;

            if (storedHash.substr(0, first) != "pbkdf2-sha256")
                return false;

            const ULONG iterations = static_cast<ULONG>(
                std::stoul(storedHash.substr(
                    first + 1, second - first - 1))
                );

            if (iterations < 100000 || iterations > 1000000)
                return false;

            const auto salt = fromHex(
                storedHash.substr(
                    second + 1, third - second - 1)
            );

            const auto expected = fromHex(
                storedHash.substr(third + 1)
            );

            if (salt.size() != SALT_SIZE ||
                expected.size() != HASH_SIZE)
                return false;

            const auto actual = deriveKey(
                password,
                salt,
                iterations
            );

            unsigned char difference = 0;

            for (size_t i = 0; i < HASH_SIZE; ++i)
            {
                difference |= actual[i] ^ expected[i];
            }

            return difference == 0;
        }
        catch (...)
        {
            return false;
        }
    }
};

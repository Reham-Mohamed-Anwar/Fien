
package com.fien.backend.user;

import java.util.List;
import java.util.Locale;
import java.util.Optional;

import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
public class CustomUserDetailsService implements UserDetailsService {

    private final UserRepository userRepository;

    public CustomUserDetailsService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Override
    public UserDetails loadUserByUsername(String login)
            throws UsernameNotFoundException {

        NormalUser normalUser = findByLogin(login)
                .orElseThrow(() -> new UsernameNotFoundException(
                        "User not found"
                ));

        // Account must be active
        boolean accountEnabled =
                "ACTIVE".equals(normalUser.getAccountStatus());

        return User.withUsername(normalUser.getUserId().toString())
                .password(normalUser.getPasswordHash())
                .roles("USER")
                .disabled(!accountEnabled)
                .build();
    }

    private Optional<NormalUser> findByLogin(String login) {

        if (login.contains("@")) {
            return userRepository.findByEmail(
                    login.trim().toLowerCase(Locale.ROOT));
        }

        // Older accounts may share a number; those sign in with their email.
        List<NormalUser> users = userRepository.findAllByPhoneNum(
                PhoneNumbers.normalize(login));

        return users.size() == 1
                ? Optional.of(users.get(0))
                : Optional.empty();
    }
}

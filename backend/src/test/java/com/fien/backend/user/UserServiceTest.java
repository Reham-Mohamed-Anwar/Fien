
package com.fien.backend.user;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;

import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mockito.ArgumentCaptor;

import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.time.LocalDate;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verifyNoInteractions;

@ExtendWith(MockitoExtension.class)
class UserServiceTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private PasswordEncoder passwordEncoder;

    @Mock
    private AuthenticationManager authenticationManager;

    @InjectMocks
    private UserService userService;

    @Test
    void register_shouldSaveUserWithEncodedPassword_whenEmailIsNew() {

        RegisterRequest request = new RegisterRequest();

        request.setUserName("Test User");
        request.setEmail("  TEST@EXAMPLE.COM  ");
        request.setPassword("Password123");
        request.setPhoneNum("01012345678");
        request.setGovernorate("Beheira");
        request.setDateOfBirth("2004-08-20");

        NormalUser savedUser = org.mockito.Mockito.mock(NormalUser.class);

        when(userRepository.existsByEmail("test@example.com"))
                .thenReturn(false);

        when(passwordEncoder.encode("Password123"))
                .thenReturn("hashed_password");

        when(userRepository.save(any(NormalUser.class)))
                .thenReturn(savedUser);

        when(savedUser.getUserId()).thenReturn(42L);

        RegisterResponse result = userService.register(request);

        assertEquals(42L, result.getUserId());
        assertEquals("User registered successfully.", result.getMessage());

        ArgumentCaptor<NormalUser> userCaptor =
                ArgumentCaptor.forClass(NormalUser.class);

        verify(userRepository).save(userCaptor.capture());

        NormalUser capturedUser = userCaptor.getValue();

        assertEquals("Test User", capturedUser.getUserName());
        assertEquals("test@example.com", capturedUser.getEmail());
        assertEquals("hashed_password", capturedUser.getPasswordHash());
        assertEquals("01012345678", capturedUser.getPhoneNum());
        assertEquals("Beheira", capturedUser.getGovernorate());
        assertEquals(true, capturedUser.isEmailVerified());
        assertEquals("ACTIVE", capturedUser.getAccountStatus());

        verify(passwordEncoder).encode("Password123");
    }

    @Test
    void register_shouldRejectDuplicateEmail_whenEmailAlreadyExists() {

        RegisterRequest request = new RegisterRequest();

        request.setUserName("Another User");
        request.setEmail("test@example.com");
        request.setPassword("Password123");

        when(userRepository.existsByEmail("test@example.com"))
                .thenReturn(true);

        assertThrows(
                IllegalArgumentException.class,
                () -> userService.register(request)
        );

        verify(userRepository).existsByEmail("test@example.com");
        verify(userRepository, never()).save(any(NormalUser.class));
        verifyNoInteractions(passwordEncoder);
    }

    @Test
    void login_shouldAuthenticateUser_whenCredentialsAreValid() {

        LoginRequest request = new LoginRequest();

        request.setLogin("  test@example.com  ");
        request.setPassword("Password123");

        Authentication expectedAuthentication =
                org.mockito.Mockito.mock(Authentication.class);

        when(authenticationManager.authenticate(
                any(UsernamePasswordAuthenticationToken.class)
        )).thenReturn(expectedAuthentication);

        Authentication result = userService.login(request);

        assertEquals(expectedAuthentication, result);

        ArgumentCaptor<UsernamePasswordAuthenticationToken> captor =
                ArgumentCaptor.forClass(
                        UsernamePasswordAuthenticationToken.class
                );

        verify(authenticationManager).authenticate(captor.capture());

        UsernamePasswordAuthenticationToken token = captor.getValue();

        assertEquals("test@example.com", token.getPrincipal());
        assertEquals("Password123", token.getCredentials());
    }

    @Test
    void login_shouldThrowException_whenCredentialsAreInvalid() {

        LoginRequest request = new LoginRequest();

        request.setLogin("test@example.com");
        request.setPassword("WrongPassword");

        when(authenticationManager.authenticate(
                any(UsernamePasswordAuthenticationToken.class)
        )).thenThrow(new BadCredentialsException("Bad credentials"));

        assertThrows(
                BadCredentialsException.class,
                () -> userService.login(request)
        );

        verify(authenticationManager).authenticate(
                any(UsernamePasswordAuthenticationToken.class)
        );
    }

    @Test
    void getCurrentUserProfile_shouldReturnUserData_withoutPasswordHash() {

        NormalUser user = new NormalUser();

        user.setUserName("Test User");
        user.setEmail("test@example.com");
        user.setPhoneNum("01012345678");
        user.setDateOfBirth(LocalDate.of(2004, 8, 20));
        user.setGovernorate("Beheira");
        user.setProfileImage(null);

        when(userRepository.findByPrincipal("7"))
                .thenReturn(Optional.of(user));

        UserProfileResponse response =
                userService.getCurrentUserProfile("7");

        assertEquals("Test User", response.getUserName());
        assertEquals("test@example.com", response.getEmail());
        assertEquals("01012345678", response.getPhoneNum());
        assertEquals(LocalDate.of(2004, 8, 20), response.getDateOfBirth());
        assertEquals("Beheira", response.getGovernorate());
        assertNull(response.getProfileImage());

        verify(userRepository).findByPrincipal("7");
    }

    @Test
    void updateCurrentUserProfile_shouldUpdateUserData_whenUserExists() {

        NormalUser user = new NormalUser();

        user.setUserName("Old Name");
        user.setEmail("test@example.com");
        user.setPhoneNum("01000000000");
        user.setGovernorate("Cairo");

        UpdateProfileRequest request = new UpdateProfileRequest();

        request.setUserName("New Name");
        request.setPhoneNum("01123456789");
        request.setDateOfBirth("2004-08-20");
        request.setGovernorate("Beheira");
        request.setProfileImage("profile.jpg");

        when(userRepository.findByPrincipal("7"))
                .thenReturn(Optional.of(user));

        UserProfileResponse response =
                userService.updateCurrentUserProfile(
                        "7",
                        request
                );

        assertEquals("New Name", response.getUserName());
        assertEquals("test@example.com", response.getEmail());
        assertEquals("01123456789", response.getPhoneNum());
        assertEquals(LocalDate.of(2004, 8, 20), response.getDateOfBirth());
        assertEquals("Beheira", response.getGovernorate());
        assertEquals("profile.jpg", response.getProfileImage());

        assertEquals("New Name", user.getUserName());
        assertEquals("01123456789", user.getPhoneNum());

        verify(userRepository).findByPrincipal("7");
    }

    @Test
    void getCurrentUserProfile_shouldThrowException_whenUserDoesNotExist() {

        when(userRepository.findByPrincipal("8"))
                .thenReturn(Optional.empty());

        assertThrows(
                IllegalArgumentException.class,
                () -> userService.getCurrentUserProfile("8")
        );

        verify(userRepository).findByPrincipal("8");
    }

    @Test
    void updateCurrentUserProfile_shouldThrowException_whenUserDoesNotExist() {

        UpdateProfileRequest request = new UpdateProfileRequest();
        request.setUserName("New Name");

        when(userRepository.findByPrincipal("8"))
                .thenReturn(Optional.empty());

        assertThrows(
                IllegalArgumentException.class,
                () -> userService.updateCurrentUserProfile(
                        "8",
                        request
                )
        );

        verify(userRepository).findByPrincipal("8");
        verify(userRepository, never()).save(any(NormalUser.class));
    }

    @Test
    void register_shouldRejectUser_whenAgeIsBelow16() {

        RegisterRequest request = new RegisterRequest();

        request.setUserName("Young User");
        request.setEmail("young@example.com");
        request.setPassword("Password123");
        request.setDateOfBirth(
                LocalDate.now().minusYears(16).plusDays(1).toString()
        );

        when(userRepository.existsByEmail("young@example.com"))
                .thenReturn(false);

        assertThrows(
                IllegalArgumentException.class,
                () -> userService.register(request)
        );

        verify(userRepository).existsByEmail("young@example.com");
        verify(userRepository, never()).save(any(NormalUser.class));

        verifyNoInteractions(passwordEncoder);
    }

    @Test
    void register_shouldAcceptUser_whenAgeIsExactly16() {

        RegisterRequest request = new RegisterRequest();

        request.setUserName("Sixteen Years User");
        request.setEmail("sixteen@example.com");
        request.setPassword("Password123");
        request.setDateOfBirth(
                LocalDate.now().minusYears(16).toString()
        );

        when(userRepository.existsByEmail("sixteen@example.com"))
                .thenReturn(false);

        when(passwordEncoder.encode("Password123"))
                .thenReturn("hashed_password");

        NormalUser savedUser =
                org.mockito.Mockito.mock(NormalUser.class);

        when(userRepository.save(any(NormalUser.class)))
                .thenReturn(savedUser);

        when(savedUser.getUserId()).thenReturn(50L);

        RegisterResponse result = userService.register(request);

        assertEquals(50L, result.getUserId());
        assertEquals("User registered successfully.", result.getMessage());

        ArgumentCaptor<NormalUser> userCaptor =
                ArgumentCaptor.forClass(NormalUser.class);

        verify(userRepository).save(userCaptor.capture());

        assertEquals(true, userCaptor.getValue().isEmailVerified());
        assertEquals("ACTIVE", userCaptor.getValue().getAccountStatus());

        verify(passwordEncoder).encode("Password123");
    }

    @Test
    void register_shouldRejectUser_whenDateOfBirthIsInFuture() {

        RegisterRequest request = new RegisterRequest();

        request.setUserName("Future User");
        request.setEmail("future@example.com");
        request.setPassword("Password123");
        request.setDateOfBirth(
                LocalDate.now().plusDays(1).toString()
        );

        when(userRepository.existsByEmail("future@example.com"))
                .thenReturn(false);

        assertThrows(
                IllegalArgumentException.class,
                () -> userService.register(request)
        );

        verify(userRepository, never()).save(any(NormalUser.class));
        verifyNoInteractions(passwordEncoder);
    }

    @Test
    void phoneNumbersHaveOneWrittenForm() {
        for (String input : new String[] {
                "01012345678", " 010 1234-5678 ", "+201012345678",
                "00201012345678", "201012345678",
                "\u0660\u0661\u0660\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668"}) {
            assertEquals("01012345678", PhoneNumbers.requireValid(input));
        }

        assertEquals("+966501234567",
                PhoneNumbers.requireValid("00966 50 123 4567"));
        assertNull(PhoneNumbers.requireValid("  "));

        for (String input : new String[] {
                "0101234567", "0131234567", "12345", "abc", "010123456789"}) {
            assertThrows(IllegalArgumentException.class,
                    () -> PhoneNumbers.requireValid(input));
        }
    }
}

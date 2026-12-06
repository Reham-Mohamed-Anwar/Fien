
package com.fien.backend.user;

import com.fien.backend.email.OtpService;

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

    @Mock
    private OtpService otpService;

    @InjectMocks
    private UserService userService;


    @Test
    void register_shouldSaveUserWithEncodedPassword_whenEmailIsNew() {

        // Arrange
        RegisterRequest request = new RegisterRequest();

        request.setUserName("Test User");
        request.setEmail("  TEST@EXAMPLE.COM  ");
        request.setPassword("Password123");
        request.setPhoneNum("01012345678");
        request.setGovernorate("Beheira");
        request.setDateOfBirth("2004-08-20");

        NormalUser savedUser =
                org.mockito.Mockito.mock(NormalUser.class);

        when(userRepository.existsByEmail("test@example.com"))
                .thenReturn(false);

        when(passwordEncoder.encode("Password123"))
                .thenReturn("hashed_password");

        when(userRepository.save(any(NormalUser.class)))
                .thenReturn(savedUser);

        when(savedUser.getUserId()).thenReturn(42L);

        when(otpService.startVerification(savedUser))
                .thenReturn("test-verification-token");

        // Act
        RegisterResponse result = userService.register(request);

        // Assert
        assertEquals(42L, result.getUserId());

        assertEquals(
                "test-verification-token",
                result.getVerificationToken()
        );

        ArgumentCaptor<NormalUser> userCaptor =
                ArgumentCaptor.forClass(NormalUser.class);

        verify(userRepository).save(userCaptor.capture());

        NormalUser capturedUser = userCaptor.getValue();

        assertEquals("Test User", capturedUser.getUserName());
        assertEquals("test@example.com", capturedUser.getEmail());
        assertEquals("hashed_password", capturedUser.getPasswordHash());
        assertEquals("01012345678", capturedUser.getPhoneNum());
        assertEquals("Beheira", capturedUser.getGovernorate());
        assertEquals(false, capturedUser.isEmailVerified());
        assertEquals("PENDING", capturedUser.getAccountStatus());

        verify(passwordEncoder).encode("Password123");
        verify(otpService).startVerification(savedUser);
    }


    @Test
    void register_shouldRejectDuplicateEmail_whenEmailAlreadyExists() {

        // Arrange
        RegisterRequest request = new RegisterRequest();

        request.setUserName("Another User");
        request.setEmail("test@example.com");
        request.setPassword("Password123");

        when(userRepository.existsByEmail("test@example.com"))
                .thenReturn(true);

        // Act & Assert
        assertThrows(
                IllegalArgumentException.class,
                () -> userService.register(request)
        );

        // Verify
        verify(userRepository).existsByEmail("test@example.com");

        verify(userRepository, never()).save(any(NormalUser.class));

        verifyNoInteractions(otpService);
    }


    @Test
    void login_shouldAuthenticateUser_whenCredentialsAreValid() {

        // Arrange
        LoginRequest request = new LoginRequest();

        request.setEmail("  TEST@EXAMPLE.COM  ");
        request.setPassword("Password123");

        Authentication expectedAuthentication =
                org.mockito.Mockito.mock(Authentication.class);

        when(authenticationManager.authenticate(
                any(UsernamePasswordAuthenticationToken.class)
        )).thenReturn(expectedAuthentication);

        // Act
        Authentication result = userService.login(request);

        // Assert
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

        // Arrange
        LoginRequest request = new LoginRequest();

        request.setEmail("test@example.com");
        request.setPassword("WrongPassword");

        when(authenticationManager.authenticate(
                any(UsernamePasswordAuthenticationToken.class)
        )).thenThrow(new BadCredentialsException("Bad credentials"));

        // Act & Assert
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

        // Arrange
        NormalUser user = new NormalUser();

        user.setUserName("Test User");
        user.setEmail("test@example.com");
        user.setPhoneNum("01012345678");
        user.setDateOfBirth(LocalDate.of(2004, 8, 20));
        user.setGovernorate("Beheira");
        user.setProfileImage(null);

        when(userRepository.findByEmail("test@example.com"))
                .thenReturn(java.util.Optional.of(user));

        // Act
        UserProfileResponse response =
                userService.getCurrentUserProfile("test@example.com");

        // Assert
        assertEquals("Test User", response.getUserName());
        assertEquals("test@example.com", response.getEmail());
        assertEquals("01012345678", response.getPhoneNum());
        assertEquals(LocalDate.of(2004, 8, 20), response.getDateOfBirth());
        assertEquals("Beheira", response.getGovernorate());
        assertNull(response.getProfileImage());

        verify(userRepository).findByEmail("test@example.com");
    }


    @Test
    void updateCurrentUserProfile_shouldUpdateUserData_whenUserExists() {

        // Arrange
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

        when(userRepository.findByEmail("test@example.com"))
                .thenReturn(java.util.Optional.of(user));

        // Act
        UserProfileResponse response =
                userService.updateCurrentUserProfile(
                        "test@example.com",
                        request
                );

        // Assert
        assertEquals("New Name", response.getUserName());
        assertEquals("test@example.com", response.getEmail());
        assertEquals("01123456789", response.getPhoneNum());
        assertEquals(LocalDate.of(2004, 8, 20), response.getDateOfBirth());
        assertEquals("Beheira", response.getGovernorate());
        assertEquals("profile.jpg", response.getProfileImage());

        // Verify actual entity was updated
        assertEquals("New Name", user.getUserName());
        assertEquals("01123456789", user.getPhoneNum());

        verify(userRepository).findByEmail("test@example.com");
    }


    @Test
    void getCurrentUserProfile_shouldThrowException_whenUserDoesNotExist() {

        // Arrange
        when(userRepository.findByEmail("unknown@example.com"))
                .thenReturn(java.util.Optional.empty());

        // Act & Assert
        assertThrows(
                IllegalArgumentException.class,
                () -> userService.getCurrentUserProfile("unknown@example.com")
        );

        verify(userRepository).findByEmail("unknown@example.com");
    }


    @Test
    void updateCurrentUserProfile_shouldThrowException_whenUserDoesNotExist() {

        // Arrange
        UpdateProfileRequest request = new UpdateProfileRequest();

        request.setUserName("New Name");

        when(userRepository.findByEmail("unknown@example.com"))
                .thenReturn(java.util.Optional.empty());

        // Act & Assert
        assertThrows(
                IllegalArgumentException.class,
                () -> userService.updateCurrentUserProfile(
                        "unknown@example.com",
                        request
                )
        );

        verify(userRepository).findByEmail("unknown@example.com");

        verify(userRepository, never()).save(any(NormalUser.class));
    }


    @Test
    void register_shouldRejectUser_whenAgeIsBelow16() {

        // Arrange
        RegisterRequest request = new RegisterRequest();

        request.setUserName("Young User");
        request.setEmail("young@example.com");
        request.setPassword("Password123");
        request.setDateOfBirth(
                LocalDate.now().minusYears(16).plusDays(1).toString()
        );

        // Act & Assert
        assertThrows(
                IllegalArgumentException.class,
                () -> userService.register(request)
        );

        // Verify
        verify(userRepository).existsByEmail("young@example.com");

        verify(userRepository, never()).save(any(NormalUser.class));

        verifyNoInteractions(passwordEncoder);
        verifyNoInteractions(otpService);
    }


    @Test
    void register_shouldAcceptUser_whenAgeIsExactly16() {

        // Arrange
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

        when(otpService.startVerification(savedUser))
                .thenReturn("test-verification-token");

        // Act
        RegisterResponse result = userService.register(request);

        // Assert
        assertEquals(50L, result.getUserId());

        assertEquals(
                "test-verification-token",
                result.getVerificationToken()
        );

        verify(userRepository).save(any(NormalUser.class));
        verify(passwordEncoder).encode("Password123");
        verify(otpService).startVerification(savedUser);
    }


    @Test
    void register_shouldRejectUser_whenDateOfBirthIsInFuture() {

        // Arrange
        RegisterRequest request = new RegisterRequest();

        request.setUserName("Future User");
        request.setEmail("future@example.com");
        request.setPassword("Password123");
        request.setDateOfBirth(
                LocalDate.now().plusDays(1).toString()
        );

        when(userRepository.existsByEmail("future@example.com"))
                .thenReturn(false);

        // Act & Assert
        assertThrows(
                IllegalArgumentException.class,
                () -> userService.register(request)
        );

        // Verify
        verify(userRepository, never()).save(any(NormalUser.class));

        verifyNoInteractions(passwordEncoder);
        verifyNoInteractions(otpService);
    }
}

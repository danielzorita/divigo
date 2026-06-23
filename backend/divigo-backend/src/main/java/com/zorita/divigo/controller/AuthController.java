package com.zorita.divigo.controller;

import com.zorita.divigo.dto.LoginDTO;
import com.zorita.divigo.dto.RegisterDTO;
import com.zorita.divigo.dto.JwtResponseDTO;
import com.zorita.divigo.service.AuthService;
import jakarta.validation.Valid;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private static final Logger logger = LoggerFactory.getLogger(AuthController.class);

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/login")
    public ResponseEntity<JwtResponseDTO> login(@Valid @RequestBody LoginDTO loginDTO) {
        logger.info("POST /api/auth/login - Email: {}", loginDTO.getEmail());
        JwtResponseDTO response = authService.login(loginDTO);
        return ResponseEntity.ok(response);
    }

    @PostMapping("/register")
    public ResponseEntity<JwtResponseDTO> register(@Valid @RequestBody RegisterDTO registerDTO) {
        logger.info("POST /api/auth/register - Email: {}", registerDTO.getEmail());
        JwtResponseDTO response = authService.register(registerDTO);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }
}

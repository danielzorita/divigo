package com.zorita.divigo.service;

import com.zorita.divigo.dto.LoginDTO;
import com.zorita.divigo.dto.RegisterDTO;
import com.zorita.divigo.dto.JwtResponseDTO;
import com.zorita.divigo.entity.Usuario;
import com.zorita.divigo.exception.ConflictException;
import com.zorita.divigo.repository.UsuarioRepository;
import com.zorita.divigo.security.JwtTokenProvider;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuthService {
    private static final Logger logger = LoggerFactory.getLogger(AuthService.class);

    private final AuthenticationManager authenticationManager;
    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenProvider jwtTokenProvider;

    public AuthService(AuthenticationManager authenticationManager,
                       UsuarioRepository usuarioRepository,
                       PasswordEncoder passwordEncoder,
                       JwtTokenProvider jwtTokenProvider) {
        this.authenticationManager = authenticationManager;
        this.usuarioRepository = usuarioRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtTokenProvider = jwtTokenProvider;
    }

    @Transactional
    public JwtResponseDTO login(LoginDTO loginDTO) {
        logger.info("Intentando login para usuario: {}", loginDTO.getEmail());
        
        try {
            Authentication authentication = authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(
                            loginDTO.getEmail(),
                            loginDTO.getPassword()
                    )
            );

            String token = jwtTokenProvider.generateToken(authentication);
            
            Usuario usuario = usuarioRepository.findByEmail(loginDTO.getEmail())
                    .orElseThrow(() -> new RuntimeException("Usuario no encontrado"));

            logger.info("Login exitoso para usuario: {}", loginDTO.getEmail());
            
            return new JwtResponseDTO(
                    token,
                    "Bearer",
                    usuario.getId(),
                    usuario.getNombre(),
                    usuario.getEmail()
            );
        } catch (Exception e) {
            logger.error("Error en login: {}", e.getMessage());
            throw new RuntimeException("Credenciales inválidas");
        }
    }

    @Transactional
    public JwtResponseDTO register(RegisterDTO registerDTO) {
        logger.info("Intentando registro para email: {}", registerDTO.getEmail());
        
        if (usuarioRepository.existsByEmail(registerDTO.getEmail())) {
            logger.warn("Email ya registrado: {}", registerDTO.getEmail());
            throw new ConflictException("El email ya está registrado");
        }

        Usuario usuario = new Usuario();
        usuario.setNombre(registerDTO.getNombre());
        usuario.setEmail(registerDTO.getEmail());
        usuario.setPassword(passwordEncoder.encode(registerDTO.getPassword()));

        Usuario usuarioGuardado = usuarioRepository.save(usuario);
        logger.info("Usuario registrado exitosamente: {}", usuarioGuardado.getEmail());

        // Autenticar automáticamente después del registro
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        registerDTO.getEmail(),
                        registerDTO.getPassword()
                )
        );

        String token = jwtTokenProvider.generateToken(authentication);

        return new JwtResponseDTO(
                token,
                "Bearer",
                usuarioGuardado.getId(),
                usuarioGuardado.getNombre(),
                usuarioGuardado.getEmail()
        );
    }
}

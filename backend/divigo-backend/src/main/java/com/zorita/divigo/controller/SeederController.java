package com.zorita.divigo.controller;

import com.zorita.divigo.dto.CrearGastoDTO;
import com.zorita.divigo.entity.Grupo;
import com.zorita.divigo.entity.Usuario;
import com.zorita.divigo.repository.GastoRepository;
import com.zorita.divigo.repository.GrupoRepository;
import com.zorita.divigo.repository.NotificacionRepository;
import com.zorita.divigo.repository.UsuarioRepository;
import com.zorita.divigo.service.GastoService;
import com.zorita.divigo.service.NotificacionService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/test")
public class SeederController {

    private final UsuarioRepository usuarioRepository;
    private final GrupoRepository grupoRepository;
    private final GastoRepository gastoRepository;
    private final NotificacionRepository notificacionRepository;
    private final PasswordEncoder passwordEncoder;
    private final GastoService gastoService;

    public SeederController(UsuarioRepository usuarioRepository, GrupoRepository grupoRepository, GastoRepository gastoRepository, NotificacionRepository notificacionRepository, PasswordEncoder passwordEncoder, GastoService gastoService) {
        this.usuarioRepository = usuarioRepository;
        this.grupoRepository = grupoRepository;
        this.gastoRepository = gastoRepository;
        this.notificacionRepository = notificacionRepository;
        this.passwordEncoder = passwordEncoder;
        this.gastoService = gastoService;
    }

    @PostMapping("/seed")
    @Transactional
    public ResponseEntity<String> seedDatabase() {
        // Limpiar base de datos
        notificacionRepository.deleteAll();
        gastoRepository.deleteAll();
        grupoRepository.deleteAll();
        usuarioRepository.deleteAll();

        // Crear Usuarios
        Usuario u1 = new Usuario();
        u1.setNombre("Tú");
        u1.setEmail("tu@ejemplo.com");
        u1.setPassword(passwordEncoder.encode("123456"));
        u1.setAvatarUrl("/uploads/avatar_tu.png");

        Usuario u2 = new Usuario();
        u2.setNombre("Juan");
        u2.setEmail("juan@ejemplo.com");
        u2.setPassword(passwordEncoder.encode("123456"));
        u2.setAvatarUrl("/uploads/avatar_juan.png");

        Usuario u3 = new Usuario();
        u3.setNombre("María");
        u3.setEmail("maria@ejemplo.com");
        u3.setPassword(passwordEncoder.encode("123456"));
        u3.setAvatarUrl("/uploads/avatar_maria.png");

        Usuario u4 = new Usuario();
        u4.setNombre("Carlos");
        u4.setEmail("carlos@ejemplo.com");
        u4.setPassword(passwordEncoder.encode("123456"));
        u4.setAvatarUrl("/uploads/avatar_carlos.png");

        usuarioRepository.saveAll(Arrays.asList(u1, u2, u3, u4));

        // Crear Grupos
        Grupo gRoma = new Grupo();
        gRoma.setNombre("Viaje a Roma");
        gRoma.getUsuarios().add(u1);
        gRoma.getUsuarios().add(u2);
        gRoma.getUsuarios().add(u3);
        grupoRepository.save(gRoma);

        Grupo gPiso = new Grupo();
        gPiso.setNombre("Piso Compartido");
        gPiso.getUsuarios().add(u1);
        gPiso.getUsuarios().add(u4);
        grupoRepository.save(gPiso);

        // Crear Gastos Roma
        List<Long> romaIds = Arrays.asList(u1.getId(), u2.getId(), u3.getId());

        CrearGastoDTO g1 = new CrearGastoDTO();
        g1.setDescripcion("Billetes de Avión");
        g1.setMonto(new BigDecimal("150.00"));
        g1.setGrupoId(gRoma.getId());
        g1.setPagadoPorId(u2.getId()); // Juan paga
        g1.setParticipantesIds(romaIds);
        g1.setCategoria("Transporte");
        gastoService.crearGasto(g1);

        CrearGastoDTO g2 = new CrearGastoDTO();
        g2.setDescripcion("Cena en Pizzería");
        g2.setMonto(new BigDecimal("60.00"));
        g2.setGrupoId(gRoma.getId());
        g2.setPagadoPorId(u1.getId()); // Tú pagas
        g2.setParticipantesIds(romaIds);
        g2.setCategoria("Comida");
        gastoService.crearGasto(g2);
        
        CrearGastoDTO g3 = new CrearGastoDTO();
        g3.setDescripcion("Entradas Coliseo");
        g3.setMonto(new BigDecimal("45.00"));
        g3.setGrupoId(gRoma.getId());
        g3.setPagadoPorId(u3.getId()); // Maria paga
        g3.setParticipantesIds(romaIds);
        g3.setCategoria("Ocio");
        gastoService.crearGasto(g3);

        CrearGastoDTO g3b = new CrearGastoDTO();
        g3b.setDescripcion("Helados en la plaza");
        g3b.setMonto(new BigDecimal("15.50"));
        g3b.setGrupoId(gRoma.getId());
        g3b.setPagadoPorId(u1.getId());
        g3b.setParticipantesIds(romaIds);
        g3b.setCategoria("Comida");
        gastoService.crearGasto(g3b);

        // Crear Gastos Piso
        List<Long> pisoIds = Arrays.asList(u1.getId(), u4.getId());
        
        CrearGastoDTO g4 = new CrearGastoDTO();
        g4.setDescripcion("Compra Supermercado");
        g4.setMonto(new BigDecimal("120.00"));
        g4.setGrupoId(gPiso.getId());
        g4.setPagadoPorId(u1.getId()); // Tú pagas
        g4.setParticipantesIds(pisoIds);
        g4.setCategoria("Comida");
        gastoService.crearGasto(g4);
        
        CrearGastoDTO g5 = new CrearGastoDTO();
        g5.setDescripcion("Factura de Luz");
        g5.setMonto(new BigDecimal("85.50"));
        g5.setGrupoId(gPiso.getId());
        g5.setPagadoPorId(u4.getId()); // Carlos paga
        g5.setParticipantesIds(pisoIds);
        g5.setCategoria("Otros");
        gastoService.crearGasto(g5);

        CrearGastoDTO g6 = new CrearGastoDTO();
        g6.setDescripcion("Internet mensual");
        g6.setMonto(new BigDecimal("30.00"));
        g6.setGrupoId(gPiso.getId());
        g6.setPagadoPorId(u1.getId());
        g6.setParticipantesIds(pisoIds);
        g6.setCategoria("Otros");
        gastoService.crearGasto(g6);

        CrearGastoDTO g7 = new CrearGastoDTO();
        g7.setDescripcion("Sillas para el salón");
        g7.setMonto(new BigDecimal("150.00"));
        g7.setGrupoId(gPiso.getId());
        g7.setPagadoPorId(u4.getId());
        g7.setParticipantesIds(pisoIds);
        g7.setCategoria("Compras");
        gastoService.crearGasto(g7);

        return ResponseEntity.ok("Base de datos limpia y poblada con éxito. (Versión Pro)");
    }
}

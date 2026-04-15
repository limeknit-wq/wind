package com.appdoggaebi.megaliferootback.controller;

import com.appdoggaebi.megaliferootback.service.AuthService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> request) {
        String idUser = request.get("idUser");
        String password = request.get("password");

        if (idUser == null || password == null) {
            return ResponseEntity.badRequest().body(Map.of(
                    "result", false,
                    "message", "아이디와 비밀번호를 입력해주세요."
            ));
        }

        Map<String, Object> result = authService.login(idUser, password);
        if (result == null) {
            return ResponseEntity.status(401).body(Map.of(
                    "result", false,
                    "message", "아이디 또는 비밀번호가 일치하지 않습니다."
            ));
        }

        result.put("result", true);
        result.put("message", "로그인 성공");
        return ResponseEntity.ok(result);
    }
}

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

    /** FC 회원가입 — 사원마스터$$ + SY_SYSUSER$$ INSERT. permitAll 적용 중. */
    @PostMapping("/sign-up")
    public ResponseEntity<?> signUp(@RequestBody Map<String, String> req) {
        String idUser = req.get("idUser");
        String password = req.get("password");
        String name = req.get("name");
        String email = req.get("email");
        String phone = req.get("phone");
        String zipcode = req.get("zipcode");
        String mainAddress = req.get("mainAddress");
        String detailAddress = req.get("detailAddress");
        if (idUser == null || password == null || name == null || email == null
                || phone == null || zipcode == null || mainAddress == null) {
            return ResponseEntity.badRequest().body(Map.of(
                    "result", false, "message", "필수 항목이 누락되었습니다."));
        }
        try {
            return ResponseEntity.ok(authService.signUp(
                    idUser, password, name, email, phone, zipcode, mainAddress, detailAddress));
        } catch (Exception e) {
            return ResponseEntity.status(500).body(Map.of(
                    "result", false, "message", "회원가입 중 오류가 발생했습니다: " + e.getMessage()));
        }
    }

    /** 아이디 중복 검사. */
    @GetMapping("/check-duplicate")
    public ResponseEntity<?> checkDuplicate(@RequestParam String idUser) {
        boolean duplicate = authService.isIdDuplicated(idUser);
        return ResponseEntity.ok(Map.of("result", true, "duplicate", duplicate));
    }
}

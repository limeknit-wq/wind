package com.appdoggaebi.megaliferootback.system.service;

import com.appdoggaebi.megaliferootback.system.domain.entity.SySYSUSER;
import com.appdoggaebi.megaliferootback.system.repository.SySysUserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class SystemUserService {

    private final SySysUserRepository sySysUserRepository;

    /**
     * 사용자 ID로 조회
     */
    public List<SySYSUSER> findByUserId(String idUser) {
        return sySysUserRepository.findByIdUser(idUser);
    }

    /**
     * 사원번호로 조회
     */
    public List<SySYSUSER> findByNoEmp(String noEmp) {
        return sySysUserRepository.findByNoEmp(noEmp);
    }

    /**
     * 사용자 인증 (기본 - 아이디와 사용여부 확인)
     */
    public Optional<SySYSUSER> authenticate(String idUser) {
        List<SySYSUSER> users = sySysUserRepository.findByIdUserAndYnUse(idUser, "Y");
        return users.isEmpty() ? Optional.empty() : Optional.of(users.get(0));
    }
}

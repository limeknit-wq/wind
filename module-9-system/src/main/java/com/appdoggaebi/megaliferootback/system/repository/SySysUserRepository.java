package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.SySYSUSER;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface SySysUserRepository extends JpaRepository<SySYSUSER, SySYSUSER.Id> {

    List<SySYSUSER> findByIdUser(String idUser);

    List<SySYSUSER> findByNoEmp(String noEmp);

    List<SySYSUSER> findByIdUserAndYnUse(String idUser, String ynUse);
}

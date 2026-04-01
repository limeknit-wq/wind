package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoJRProductRST;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BoProductRepository extends JpaRepository<BoJRProductRST, String> {

    List<BoJRProductRST> findByCategory(String category);
}

package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerVoice;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcCustomerVoice.fcCustomerVoice;

@Repository
public class FcCustomerVoiceQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcCustomerVoiceQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcCustomerVoice save(FcCustomerVoice voice) {
        if (voice.getId() == null) {
            em.persist(voice);
            return voice;
        }
        return em.merge(voice);
    }

    /** 고객의 음성 파일 목록 (최신 등록순). */
    public List<FcCustomerVoice> findByCustomerIdDesc(Long customerId) {
        return queryFactory.selectFrom(fcCustomerVoice)
                .where(
                        fcCustomerVoice.customerId.eq(customerId),
                        fcCustomerVoice.deletedYn.eq("F")
                )
                .orderBy(fcCustomerVoice.registeredAt.desc(), fcCustomerVoice.id.desc())
                .fetch();
    }

    public Optional<FcCustomerVoice> findById(Long id) {
        return Optional.ofNullable(queryFactory.selectFrom(fcCustomerVoice)
                .where(fcCustomerVoice.id.eq(id), fcCustomerVoice.deletedYn.eq("F"))
                .fetchOne());
    }
}

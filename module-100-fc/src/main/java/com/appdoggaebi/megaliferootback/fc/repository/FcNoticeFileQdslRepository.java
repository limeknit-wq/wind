package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcNoticeFile;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcNoticeFile.fcNoticeFile;

@Repository
public class FcNoticeFileQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcNoticeFileQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcNoticeFile save(FcNoticeFile file) {
        if (file.getId() == null) {
            em.persist(file);
            return file;
        }
        return em.merge(file);
    }

    public Optional<FcNoticeFile> findById(Long id) {
        return Optional.ofNullable(em.find(FcNoticeFile.class, id));
    }

    public List<FcNoticeFile> findByNoticeIdOrderByIdAsc(Long noticeId) {
        return queryFactory
                .selectFrom(fcNoticeFile)
                .where(fcNoticeFile.noticeId.eq(noticeId))
                .orderBy(fcNoticeFile.id.asc())
                .fetch();
    }

    public List<FcNoticeFile> findByNoticeIdIn(Collection<Long> noticeIds) {
        if (noticeIds == null || noticeIds.isEmpty()) return List.of();
        return queryFactory
                .selectFrom(fcNoticeFile)
                .where(fcNoticeFile.noticeId.in(noticeIds))
                .fetch();
    }

    public void delete(FcNoticeFile file) {
        FcNoticeFile target = em.contains(file) ? file : em.merge(file);
        em.remove(target);
    }

    public void deleteAll(Collection<FcNoticeFile> files) {
        for (FcNoticeFile f : files) delete(f);
    }
}

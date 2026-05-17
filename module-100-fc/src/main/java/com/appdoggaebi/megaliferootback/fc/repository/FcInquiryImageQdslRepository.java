package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcInquiryImage;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcInquiryImage.fcInquiryImage;

@Repository
public class FcInquiryImageQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcInquiryImageQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcInquiryImage save(FcInquiryImage image) {
        if (image.getId() == null) {
            em.persist(image);
            return image;
        }
        return em.merge(image);
    }

    public Optional<FcInquiryImage> findById(Long id) {
        return Optional.ofNullable(em.find(FcInquiryImage.class, id));
    }

    public List<FcInquiryImage> findByInquiryIdOrderByIdAsc(Long inquiryId) {
        return queryFactory
                .selectFrom(fcInquiryImage)
                .where(fcInquiryImage.inquiryId.eq(inquiryId))
                .orderBy(fcInquiryImage.id.asc())
                .fetch();
    }

    public void delete(FcInquiryImage image) {
        FcInquiryImage target = em.contains(image) ? image : em.merge(image);
        em.remove(target);
    }

    public void deleteAll(Collection<FcInquiryImage> images) {
        for (FcInquiryImage img : images) delete(img);
    }
}

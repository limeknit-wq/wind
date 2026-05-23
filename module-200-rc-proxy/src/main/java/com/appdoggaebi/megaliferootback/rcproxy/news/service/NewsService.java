package com.appdoggaebi.megaliferootback.rcproxy.news.service;

import com.appdoggaebi.megaliferootback.rcproxy.news.external.RootCommonNewsClient;
import com.appdoggaebi.megaliferootback.rcproxy.news.external.dto.RcNewsPage;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class NewsService {

    private final RootCommonNewsClient rootCommonNewsClient;

    public RcNewsPage list(String keyword, int page, int size) {
        return rootCommonNewsClient.list(keyword, page, size);
    }
}

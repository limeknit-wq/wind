package com.appdoggaebi.megaliferootback.rcproxy.news.controller;

import com.appdoggaebi.megaliferootback.rcproxy.news.external.dto.RcNewsPage;
import com.appdoggaebi.megaliferootback.rcproxy.news.service.NewsService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * root-common-back 의 뉴스 데이터를 megalife 클라이언트에 proxy.
 * 응답은 root-common-back의 Spring Page&lt;NewsListItem&gt; 그대로 패스스루.
 */
@RestController
@RequestMapping("/api/v1/news")
@RequiredArgsConstructor
public class NewsController {

    private final NewsService newsService;

    @GetMapping
    public RcNewsPage list(
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return newsService.list(keyword, page, size);
    }
}

package com.appdoggaebi.megaliferootback.fc.external;

import org.apache.pdfbox.Loader;
import org.apache.pdfbox.io.RandomAccessReadBuffer;
import org.apache.pdfbox.multipdf.PDFMergerUtility;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDPage;
import org.apache.pdfbox.pdmodel.PDPageContentStream;
import org.apache.pdfbox.pdmodel.common.PDRectangle;
import org.apache.pdfbox.pdmodel.graphics.image.PDImageXObject;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * 팩스 전송용 PDF 병합.
 * - 이미지(JPG/PNG) → A4 1페이지 PDF
 * - PDF → 그대로
 * - 모든 PDF 를 한 파일로 병합 (페이지 순서 보존)
 *
 * 팝빌 팩스 API 는 단일 PDF 또는 여러 파일을 받지만, 페이지 순서 보장과 표지 부착 위해
 * 한 PDF 로 병합한 뒤 전송하는 게 안정적.
 */
@Service
public class PdfMergeService {

    public static class Input {
        public final byte[] data;
        public final String mime;
        public final String fileName;

        public Input(byte[] data, String mime, String fileName) {
            this.data = data;
            this.mime = mime;
            this.fileName = fileName;
        }
    }

    /**
     * 여러 입력 파일을 단일 PDF 바이트로 병합. 입력 순서대로 페이지 합쳐짐.
     * 각 입력의 페이지 수 합도 함께 반환.
     */
    public Result merge(List<Input> inputs) throws IOException {
        List<byte[]> pdfBytesList = new ArrayList<>(inputs.size());
        for (Input in : inputs) {
            if (in.mime != null && in.mime.startsWith("image/")) {
                pdfBytesList.add(imageToPdf(in.data, in.fileName));
            } else if (in.mime != null && in.mime.equals("application/pdf")) {
                pdfBytesList.add(in.data);
            } else {
                // 확장자 기반 폴백
                String lower = in.fileName == null ? "" : in.fileName.toLowerCase();
                if (lower.endsWith(".jpg") || lower.endsWith(".jpeg") || lower.endsWith(".png")) {
                    pdfBytesList.add(imageToPdf(in.data, in.fileName));
                } else if (lower.endsWith(".pdf")) {
                    pdfBytesList.add(in.data);
                } else {
                    throw new IOException("지원하지 않는 형식: " + in.fileName + " (mime=" + in.mime + ")");
                }
            }
        }

        ByteArrayOutputStream out = new ByteArrayOutputStream();
        PDFMergerUtility merger = new PDFMergerUtility();
        merger.setDestinationStream(out);
        for (byte[] b : pdfBytesList) {
            merger.addSource(new RandomAccessReadBuffer(b));
        }
        merger.mergeDocuments(null);

        byte[] mergedBytes = out.toByteArray();
        int totalPages;
        try (PDDocument doc = Loader.loadPDF(mergedBytes)) {
            totalPages = doc.getNumberOfPages();
        }
        return new Result(mergedBytes, totalPages);
    }

    private byte[] imageToPdf(byte[] imageBytes, String fileName) throws IOException {
        try (PDDocument doc = new PDDocument(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            PDPage page = new PDPage(PDRectangle.A4);
            doc.addPage(page);

            PDImageXObject img = PDImageXObject.createFromByteArray(doc, imageBytes, fileName);

            // 이미지 가로/세로 비율 유지하며 A4 안에 맞춤 (여백 30pt)
            float margin = 30f;
            float pageW = PDRectangle.A4.getWidth() - margin * 2;
            float pageH = PDRectangle.A4.getHeight() - margin * 2;
            float imgRatio = (float) img.getWidth() / (float) img.getHeight();
            float drawW, drawH;
            if (pageW / imgRatio <= pageH) {
                drawW = pageW;
                drawH = pageW / imgRatio;
            } else {
                drawH = pageH;
                drawW = pageH * imgRatio;
            }
            float x = (PDRectangle.A4.getWidth() - drawW) / 2;
            float y = (PDRectangle.A4.getHeight() - drawH) / 2;

            try (PDPageContentStream cs = new PDPageContentStream(doc, page)) {
                cs.drawImage(img, x, y, drawW, drawH);
            }
            doc.save(out);
            return out.toByteArray();
        }
    }

    public static class Result {
        public final byte[] mergedPdfBytes;
        public final int totalPages;

        public Result(byte[] mergedPdfBytes, int totalPages) {
            this.mergedPdfBytes = mergedPdfBytes;
            this.totalPages = totalPages;
        }
    }
}

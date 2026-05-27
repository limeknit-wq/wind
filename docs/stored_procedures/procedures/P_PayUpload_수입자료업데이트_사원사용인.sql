
/***************************************************************/
/*
-- 작성일	:	2016.05.13
-- 작성자	:	B.S.H
-- 설명		:	원장 업로드 후 
                사용인정보를 이용해서 [점포코드/계약관리자] 데이터를 관련 테이블에 업데이트
		   
-- 변경이력	:	

-- PROC : EXEC [GaSysII]..[P_PayUpload_수입자료업데이트_사원사용인] '201603','ISR101','RAW_교보생명_공제내역'
-- Drop Proc [P_PayUpload_수입자료업데이트_사원사용인]
*/
/***************************************************************/

CREATE PROC [dbo].[P_PayUpload_수입자료업데이트_사원사용인]
 @업적년월   VARCHAR(6)   = '',
 @보험사코드 VARCHAR(10)  = '',
 @테이블명   VARCHAR(100) = ''
AS
SET NOCOUNT ON;

--DECLARE @본문 VARCHAR(2000) , @본문2 VARCHAR(2000) 


IF (@보험사코드 = 'ISR101' AND @테이블명 = 'RAW_교보생명_사원별조서') 
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_교보생명_사원별조서 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.사원코드 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월
		   AND ISNULL(A.사원코드,'') <> ''
		    

    END
ELSE IF (@보험사코드 = 'ISR102' AND @테이블명 = 'RAW_동부생명_FP시상') 
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_동부생명_FP시상 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.모집코드 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월
		   AND ISNULL(A.모집코드,'') <> ''
    END
ELSE IF (@보험사코드 = 'ISR103' AND @테이블명 = 'RAW_동양생명_FP시상') 
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_동양생명_FP시상 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.원수사사원번호 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월
		   AND ISNULL(A.원수사사원번호,'') <> ''
    END
ELSE IF (@보험사코드 = 'ISR104' AND @테이블명 = 'RAW_흥국생명_사원별업적') 
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_흥국생명_사원별업적 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.사원코드 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월
		   AND ISNULL(A.사원코드,'') <> ''
    END

		 
ELSE IF (@보험사코드 = 'ISR107' AND @테이블명 = 'RAW_한화생명_시상')
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_한화생명_시상 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.사원코드 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월
		   AND ISNULL(A.사원코드,'') <> ''
    END
 
ELSE IF (@보험사코드 = 'ISR107' AND @테이블명 = 'RAW_한화생명_기타수수료')
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_한화생명_기타수수료 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.FP고유번호 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월
		   AND ISNULL(A.FP고유번호,'') <> ''
    END

ELSE IF (@보험사코드 = 'ISR108' AND @테이블명 = 'RAW_삼성생명_설계사')
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_삼성생명_설계사 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.FP코드 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월
		   AND ISNULL(A.FP코드,'') <> ''
    END

ELSE IF (@보험사코드 = 'ISR112' AND @테이블명 = 'RAW_메트라이프생명_인별') 
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,''),
			   모집자코드 = CONVERT(VARCHAR(20),CONVERT(INT, A.모집자코드))  --모집자코드 앞 0 제거
          FROM RAW_메트라이프생명_인별 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND CONVERT(VARCHAR(20),CONVERT(INT, A.모집자코드)) = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))               
		 WHERE A.업적년월 = @업적년월
		   AND ISNULL(A.모집자코드,'') <> ''
    END

ELSE IF (@보험사코드 = 'ISR112' AND @테이블명 = 'RAW_메트라이프생명_인별시상')
	BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,''),
			   사원코드 = CONVERT(VARCHAR(20),CONVERT(INT, A.사원코드))  --모집자코드 앞 0 제거
          FROM RAW_메트라이프생명_인별시상 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND CONVERT(VARCHAR(20),CONVERT(INT, A.사원코드)) = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))               
		 WHERE A.업적년월 = @업적년월
		   AND ISNULL(A.사원코드,'') <> ''
    END
	
ELSE IF (@보험사코드 = 'ISR113' AND @테이블명 = 'RAW_DGB생명_사원별업적')
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,''),
			   모집자코드 = CONVERT(VARCHAR(20),CONVERT(INT, A.모집자코드))  --모집자코드 앞 0 제거
          FROM RAW_DGB생명_사원별업적 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.모집자코드 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))               
		 WHERE A.업적년월 = @업적년월
		   AND ISNULL(A.모집자코드,'') <> ''
    END

ELSE IF (@보험사코드 = 'ISR114' AND @테이블명 = 'RAW_라이나생명_프로모션') 
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_라이나생명_프로모션 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.사용인코드 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월  
		   AND ISNULL(A.사용인코드,'') <> ''       
    END

ELSE IF (@보험사코드 = 'ISR120' AND @테이블명 = 'RAW_처브라이프_프로모션') 
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_처브라이프_프로모션 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.수금FC코드 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월  
		   AND ISNULL(A.수금FC코드,'') <> ''       
    END

ELSE IF (@보험사코드 = 'ISR203' AND @테이블명 = 'RAW_MG손보_운영비') 
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_MG손보_운영비 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.FP코드 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월  
		   AND ISNULL(A.FP코드,'') <> ''       
    END

ELSE IF (@보험사코드 = 'ISR205' AND @테이블명 = 'RAW_메리츠화재_프로모션2')
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_메리츠화재_프로모션2 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.모집자코드 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월  
		   AND ISNULL(A.모집자코드,'') <> ''       
    END

ELSE IF (@보험사코드 = 'ISR204' AND @테이블명 = 'RAW_AIG손보_프로모션2')		--2016.10.07 추가
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_AIG손보_프로모션2 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.모집코드 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월  
		   AND ISNULL(A.모집코드,'') <> ''       
    END


ELSE IF (@보험사코드 = 'ISR212' AND @테이블명 = 'RAW_농협손보_프로모션2')		--2016.12.19 추가
    BEGIN
        UPDATE A  
		   SET 점포코드   = ISNULL(C.직상점포코드,''),
		       계약관리자 = ISNULL(C.사원코드,'')
          FROM RAW_농협손보_프로모션2 A
               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.사용인코드 = B.사용인코드
       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
         WHERE A.업적년월 = @업적년월  
		   AND ISNULL(A.사용인코드,'') <> ''       
    END

--ELSE IF (@보험사코드 = 'ISR202' AND @테이블명 = 'RAW_동부화재_비례소득')		--2016.11.28 추가
--    BEGIN
--        UPDATE A  
--		   SET 점포코드   = ISNULL(C.점포코드,''),
--		       계약관리자 = ISNULL(C.사원코드,'')
--          FROM RAW_동부화재_비례소득 A
--               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.사용인코드 = B.사용인코드
--       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
--         WHERE A.업적년월 = @업적년월  
--		   AND ISNULL(A.사용인코드,'') <> ''
-- 
--    END
--ELSE IF (@보험사코드 = 'ISR209' AND @테이블명 = 'RAW_롯데손보_기본')		--2016.11.28 추가
--    BEGIN
--        UPDATE A  
--		   SET 점포코드   = ISNULL(C.점포코드,''),
--		       계약관리자 = ISNULL(C.사원코드,'')
--          FROM RAW_롯데손보_기본 A
--               LEFT OUTER JOIN 사원_사용인코드 B    (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.사용인코드 = B.사용인코드
--       	       LEFT OUTER JOIN 사원마스터_시점별V C (NOLOCK) ON B.보험사코드 = @보험사코드 AND C.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(C.시작년월,6) AND LEFT(C.종료년월,6))			   
--         WHERE A.업적년월 = @업적년월  
--		   AND ISNULL(A.사용인코드,'') <> ''  
--		   AND ISNULL(A.점포코드,'') <> ''      
--    END

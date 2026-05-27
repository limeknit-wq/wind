
/***************************************************************/
/*
-- 작성일	:	2016.05.13
-- 작성자	:	B.S.H
-- 설명		:	원장 업로드 후 임차관련 테이블 업데이트
		   
-- 변경이력	:	

-- PROC : EXEC [GaSysII]..[P_PayUpload_수입자료업데이트_임차] '201603','ISR101','RAW_교보생명_공제내역'
-- Drop Proc [P_PayUpload_수입자료업데이트_임차]
*/
/***************************************************************/

CREATE PROC [dbo].[P_PayUpload_수입자료업데이트_임차]
 @업적년월   VARCHAR(6)   = '',
 @보험사코드 VARCHAR(10)  = '',
 @테이블명   VARCHAR(100) = ''
AS
SET NOCOUNT ON;

--DECLARE @본문 VARCHAR(2000) , @본문2 VARCHAR(2000) 


IF (@보험사코드 = 'ISR101' AND @테이블명 = 'RAW_교보생명_공제내역') 
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_교보생명_공제내역 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.구매요청기관코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END
ELSE IF (@보험사코드 = 'ISR101' AND @테이블명 = 'RAW_교보생명_오피스비용') 
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_교보생명_오피스비용 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.기관번호 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END
ELSE IF (@보험사코드 = 'ISR101' AND @테이블명 = 'RAW_교보생명_지사시상') 
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_교보생명_지사시상 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.기관코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END
ELSE IF (@보험사코드 = 'ISR101' AND @테이블명 = 'RAW_교보생명_지역시상') 
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_교보생명_지역시상 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.지점코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END

ELSE IF (@보험사코드 = 'ISR102' AND @테이블명 = 'RAW_동부생명_임차환수') 
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_동부생명_임차환수 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.원수사지사코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END
ELSE IF (@보험사코드 = 'ISR103' AND @테이블명 = 'RAW_동양생명_임차평가환수')
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_동양생명_임차평가환수 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.원장팀코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END
ELSE IF (@보험사코드 = 'ISR104' AND @테이블명 = 'RAW_흥국생명_당월임차환수') 
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_흥국생명_당월임차환수 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.원장팀코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월	
		   
		  UPDATE A
			SET 달성율 = CONVERT(NUMERIC(4,1), ROUND(달성율 * 100,1,1 ))
			,	환수율 = CONVERT(NUMERIC(4,1), ROUND(환수율 * 100,1,1 ))
			FROM RAW_흥국생명_당월임차환수 A
			WHERE A.업적년월 = @업적년월	
    END
ELSE IF (@보험사코드 = 'ISR105' AND @테이블명 = 'RAW_KDB생명_임차평가환수')
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_KDB생명_임차평가환수 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.원장지사코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END

ELSE IF (@보험사코드 = 'ISR106' AND @테이블명 = 'RAW_미래에셋생명_임차평가환수')
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_미래에셋생명_임차평가환수 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.원장팀코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END

ELSE IF (@보험사코드 = 'ISR108' AND @테이블명 = 'RAW_삼성생명_임차건별')
    BEGIN	      
          UPDATE A  
		     SET 점포코드   = (CASE WHEN LEN(A.그룹) = 10 THEN A.그룹 ELSE B.점포코드 END),   --손민대리가 구점포코드(4자리)로 엑셀원장 생성함으로
			     계약관리자 = ''
		    FROM RAW_삼성생명_임차건별 A
		         LEFT OUTER JOIN 점포마스터 B (NOLOCK) ON A.그룹 = B.과거점포코드
           WHERE A.업적년월 = @업적년월		 
    END

ELSE IF (@보험사코드 = 'ISR112' AND @테이블명 = 'RAW_메트라이프생명_임차평가환수') 
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_메트라이프생명_임차평가환수 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END
		
ELSE IF (@보험사코드 = 'ISR117' AND @테이블명 = 'RAW_현대라이프_임차평가환수')
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_현대라이프_임차평가환수 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.원장지점코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END
	
ELSE IF (@보험사코드 = 'ISR119' AND @테이블명 = 'RAW_KB생명_임차')
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_KB생명_임차 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.그룹 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END

ELSE IF (@보험사코드 = 'ISR201' AND @테이블명 = 'RAW_KB손보_지역시상')
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_KB손보_지역시상 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.원장지점코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END

ELSE IF (@보험사코드 = 'ISR201' AND @테이블명 = 'RAW_KB손보_지사시상')
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_KB손보_지사시상 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.원장지점코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END

ELSE IF (@보험사코드 = 'ISR202' AND @테이블명 = 'RAW_동부화재_지역시상')
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_동부화재_지역시상 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.원장지점코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END


ELSE IF (@보험사코드 = 'ISR207' AND @테이블명 = 'RAW_현대해상_지역시상') 
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_현대해상_지역시상 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.원장지점코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END

--2016.10.11 이정임주임
ELSE IF (@보험사코드 = 'ISR103' AND @테이블명 = 'RAW_동양생명_협회등록응시료환수') 
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_동양생명_협회등록응시료환수 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END
--2016.10.19 손민대리
ELSE IF (@보험사코드 = 'ISR201' AND @테이블명 = 'RAW_KB손보_응시료공제') 
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_KB손보_응시료공제 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END
--2016.10.19 손민대리
ELSE IF (@보험사코드 = 'ISR201' AND @테이블명 = 'RAW_KB손보_통신요금공제') 
    BEGIN	      
          UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_KB손보_통신요금공제 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월		 
    END
--2016.11.08 김선숙대리
/*
	지사코드 및 FP코드 로 점포코드 매칭 처리 (지사코드 와 FP코드 중복발생시 업데이트 필요)
*/
  /*ELSE IF (@보험사코드 = 'ISR206' AND @테이블명 = 'RAW_한화손보_인별시상') 
    BEGIN	      
           UPDATE A  
		     SET 점포코드 = ISNULL(B.점포코드,'')
		    FROM RAW_한화손보_인별시상 A
		         INNER JOIN 점포_원수사등록지사코드 B (NOLOCK) ON B.보험사코드 = @보험사코드 AND A.코드 = B.등록지사코드
           WHERE A.업적년월 = @업적년월	
		   
		   UPDATE A  
		     SET 점포코드 = ISNULL(D.점포코드,'')
		    FROM RAW_한화손보_인별시상 A
		         INNER JOIN 사원_사용인코드						B   (NOLOCK) ON A.코드 = B.사용인코드 AND B.보험사코드 = @보험사코드
				 --INNER JOIN 사원마스터v							C	(NOLOCK) ON	B.사원코드 = C.사원코드
				 inner join 사원점포변경이력 H (NOLOCK) ON B.사원코드 = H.사원코드  AND @업적년월 BETWEEN LEFT(H.시작년월,6) AND LEFT(H.종료년월,6) 
				 INNER JOIN F_ORG_TopDown_현시점('0000000001')	D	ON	H.직상점포코드 = D.점포코드

           WHERE A.업적년월 = @업적년월		 
    END
	*/
	--select * from 사원마스터


	


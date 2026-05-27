

/***************************************************************/
/*
-- 작성일	:	2016.05.19
-- 작성자	:	B.S.H
-- 설명		:	원장 업로드 후 계약구분정보 업데이트
		   
-- 변경이력	:	

-- PROC : EXEC [GaSysII]..[P_PayUpload_수입자료업데이트_계약구분] '201610','ISR117','RAW_교보생명_공제내역'
-- Drop Proc [P_PayUpload_수입자료업데이트_계약구분]
*/
/***************************************************************/

CREATE PROC [dbo].[P_PayUpload_수입자료업데이트_계약구분]
 @업적년월   VARCHAR(6)   = '',
 @보험사코드 VARCHAR(10)  = '',
 @테이블명   VARCHAR(100) = ''
AS
SET NOCOUNT ON;

DECLARE 
 @본문      VARCHAR(MAX) = '' 
--************************** 임시테이블 생성 (시작) **************************
--
--************************** 임시테이블 생성 (끝) **************************

  --1.예외상황-1 ---------------------------------------------------------//시작
  IF (@테이블명 = 'RAW_KB손보_장기성과')
  BEGIN
        --환수(취소/철회)로 들어온 증번은 모두 계약구분정보를 환수(C08)로 수정한다.
        UPDATE A
		   SET 계약구분정보 = 'C08',
		       계약상세정보 = '취소/철회' 
          FROM RAW_KB손보_장기성과 A
         WHERE A.업적년월 = @업적년월
           AND A.계약구분정보 = 'C02'  --유지     	
       	   AND EXISTS (SELECT 증권번호
                         FROM RAW_KB손보_장기성과 B (NOLOCK)   
                        WHERE A.업적년월 = B.업적년월
       				      AND A.증권번호 = B.증권번호
       				      AND B.업적년월 = @업적년월
                          AND B.계약구분정보 = 'C08' 
                          AND B.계약상세정보 = '취소/철회' 
       				   )
  END
  ELSE IF (@테이블명 = 'RAW_MG손보_장기비례')
  BEGIN
        --MG손보 계약구분/상세 정보 수정.
        UPDATE A
		   SET 
               계약구분정보 = (CASE WHEN 구분 = '비례'                           THEN 'C02' 
                                    WHEN 구분 = '환수' AND 계약상세정보 = '계속' THEN 'C10' 
        		 	                WHEN 구분 = '환수' AND 계약상세정보 = '부활' THEN 'C09'
                                    END),
               계약상세정보 = (CASE WHEN 구분 = '비례'                           THEN '유지' 
                                    WHEN 구분 = '환수' AND 계약상세정보 = '계속' THEN '감액' 
        			                WHEN 구분 = '환수' AND 계약상세정보 = '부활' THEN '부활'
                                    END)
         FROM RAW_MG손보_장기비례 A
        WHERE 업적년월 = @업적년월  
          AND 계약상세정보 IN ('계속','부활')
  END
  ELSE IF (@테이블명 = 'RAW_농협생명_계약건별')
  BEGIN
        --농협생명 (모집계약관리 > 0 AND 정산성적_N_CPC < 0) 계약구분정보를 감액(C10) 수정
        UPDATE RAW_농협생명_계약건별
		   SET 계약구분정보 = 'C10'         
        WHERE 업적년월 = @업적년월  
          AND 모집계약관리 > 0
		  AND 정산성적_N_CPC < 0
  END	
  ELSE IF (@테이블명 = 'RAW_라이나생명_계약건별')
  BEGIN
        --라이나생명 (환수사유 = 승환 AND NET_AFYC < 0)    계약구분정보를 승환(C11) 수정
        UPDATE RAW_라이나생명_계약건별
		   SET 계약구분정보 = 'C11'         
         WHERE 업적년월 = @업적년월  
           AND 환수사유 = '승환'
		   --AND NET_AFYC < 0
		   --AND 계약상태 = '유지'

		--2016.11.23 이희정과장
		UPDATE RAW_라이나생명_계약건별
		   SET 계약구분정보 = 'C15'		--무효해지      
         WHERE 업적년월 = @업적년월  
           AND 환수사유 = '해지'
		   AND NET_AFYC < 0
		   AND 계약상태 IN ('특별해지','청약철회','유지')

		UPDATE RAW_라이나생명_계약건별
		   SET 계약구분정보 = 'C08'		--환수      
         WHERE 업적년월 = @업적년월  
           AND NET_AFYC < 0
		   AND (환수사유 = '실효' AND 계약상태 = '실효') OR (환수사유 = '해약' AND 계약상태 = '해약')

		UPDATE RAW_라이나생명_계약건별
		   SET 계약구분정보 = 'C08'		--환수     
         WHERE 업적년월 = @업적년월  
           AND NET_AFYC = 0
		   AND 환수사유 = '부분환급' AND 계약상태 = '소멸'

		UPDATE RAW_라이나생명_계약건별
		   SET 계약구분정보 = 'C10'		--감액       
         WHERE 업적년월 = @업적년월  
		   AND NET_AFYC < 0
		   AND (환수사유 = '감액' AND 계약상태 = '유지') OR (환수사유 = '특약해지' AND 계약상태 = '유지') OR (환수사유 = '특약해지' AND 계약상태 = '납입면제')


		UPDATE RAW_라이나생명_계약건별
		   SET 계약구분정보 = 'C02'		-- 유지     
         WHERE 업적년월 = @업적년월  
           AND 환수사유 = '특약해지'		
		   AND NET_AFYC = 0
		   AND 계약상태 ='유지'

		UPDATE RAW_라이나생명_계약건별
		   SET 계약구분정보 = 'C02'		-- 유지     
         WHERE 업적년월 = @업적년월  
           AND 환수사유 = ''
		   AND NET_AFYC = 0
		   AND 계약상태 IN ('납입면제','소멸','유지','해약')

		--유지 건 중에 계약월이 업적월이 아닌것 중, 최소 회차건은 부활로
		UPDATE A
		   SET A.계약구분정보 = 'C09'		-- 부활 
		  FROM RAW_라이나생명_계약건별 A
		  LEFT OUTER JOIN (
							SELECT 증권번호, MIN(CONVERT(SMALLINT, 회차)) AS 회차
							  FROM RAW_라이나생명_계약건별
							 WHERE 업적년월 = @업적년월  
							   AND 환수사유 = ''
							   AND NET_AFYC > 0
							   AND 계약상태 = '유지'
							   GROUP BY 증권번호
							   ) B ON A.증권번호 = B.증권번호
         WHERE 업적년월 = @업적년월  
           AND 환수사유 = ''
		   AND NET_AFYC > 0
		   AND 계약상태 = '유지'
		   AND A.회차 = B.회차
		   AND LEFT(A.계약일,6) <> @업적년월
		   
		--승환 건 중에 계약월이 업적월이 아닌것 중, 최소 회차건은 부활로
		UPDATE A
		   SET A.계약구분정보 = 'C09'		-- 부활
		   FROM RAW_라이나생명_계약건별 A
		  LEFT OUTER JOIN (
							SELECT 증권번호, MIN(CONVERT(SMALLINT, 회차)) AS 회차
							  FROM RAW_라이나생명_계약건별
							 WHERE 업적년월 = @업적년월   
							   AND 환수사유 = '승환'
							   AND NET_AFYC > 0
							   GROUP BY 증권번호
							   ) B ON A.증권번호 = B.증권번호	 
		
		 WHERE A.업적년월 = @업적년월  
           AND A.환수사유 = '승환'
		   AND A.NET_AFYC > 0
		   AND A.회차 = B.회차
		   AND LEFT(A.계약일,6) <> @업적년월 
  END
  ELSE IF (@테이블명 = 'RAW_롯데손보_기본')
  BEGIN
        --1.롯데손보 (종류 = 일반)    계약구분정보를 일반/화재(C13) 수정
        UPDATE RAW_롯데손보_기본
		   SET 계약구분정보 = 'C13'
		       ,계약상세정보 = '일반/화재'
			   ,회차 = 1
         WHERE 업적년월 = @업적년월  
           AND 종류 = '일반'
        
        --2.롯데손보 (종류 = 자동차)    계약구분정보를 자동차(CAR) 수정
        UPDATE RAW_롯데손보_기본
		   SET 계약구분정보 = 'CAR'
		       ,계약상세정보 = '자동차'
			   ,회차 = 1
         WHERE 업적년월 = @업적년월  
           AND 종류 = '자동차'

		--3.   -> 증권번호 마지막 2자리에 따라 계약상태가 변경됨.
        /*
           B1,B2 = 부활     --> C09(부활)
           P1,P2 = 증액     --> C12(증액)
           R1,R2 = 감액     --> C10(감액)
           H1,H2 = 해지     --> C15(무효해지)
           S1,S2 = 실효     --> C08(환수)
           CH = 철회        --> C15(무효해지)

           N = 납기변경     --> ???
           O = 취소         --> C15(무효해지)
        */
        UPDATE RAW_롯데손보_기본
           SET 계약구분정보 = (CASE WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호))-1,2) IN ('B1','B2') THEN 'C09' --C09(부활)
		  	                        WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호))-1,2) IN ('P1','P2') THEN 'C12' --C12(증액)
			                        WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호))-1,2) IN ('R1','R2') THEN 'C10' --C10(감액)
									WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호))-1,2) IN ('S1','S2') THEN 'C08'  -- C08(환수)
									WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호))-1,2) IN ('H1','H2','CH') THEN 'C15'  -- C15(무효해지)
			                        
			                        WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호)),1) = 'N' THEN 'C08'  --어떤 계약상태인지 모름(우선적으로 환수처리) : 추후변경해야 함.
			                        WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호)),1) = 'O' THEN 'C15'  -- C15(무효해지)
			                        END)
			--상태 내용 업데이트
			,		   상태 = (CASE WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호))-1,2) IN ('B1','B2')	THEN '부활'  --C09(부활)
		  	                        WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호))-1,2) IN ('P1','P2')	THEN '증액'  --C12(증액)
			                        WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호))-1,2) IN ('R1','R2')	THEN '감액'  --C10(감액)
									WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호))-1,2) IN ('H1','H2')	THEN '무효해지'  -- C15(무효해지)
									WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호))-1,2) IN ('S1','S2')	THEN '실효'      -- C08(환수)
									WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호))-1,2) IN ('CH')		THEN '무효해지'  -- C15(무효해지)
			                        
			                        WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호)),1) = 'N' THEN '납기변경'
			                        WHEN SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호)),1) = 'O' THEN '무효해지'  -- C15(무효해지)
			                        END)
         WHERE 업적년월 = @업적년월
		   AND (    SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호))-1,2) IN ('B1','B2','H1','H2','P1','P2','R1','R2','S1','S2','CH')
                 OR SUBSTRING(RTRIM(증권번호),DATALENGTH(RTRIM(증권번호)),1) IN ('N','O') )

        --3.C08(환수)설정
        UPDATE RAW_롯데손보_기본
		   SET 계약구분정보 = 'C08'
         WHERE 업적년월 = @업적년월  
           AND 계약구분정보 = 'C02'
           AND ((처리구분 = '취소/철회') OR (처리구분 = '' AND 기본수당수수료 + 수금수당수수료 < 0))

        --4.C08(환수)설정
        UPDATE RAW_롯데손보_기본
		   SET 계약구분정보 = 'C08'
         WHERE 업적년월 = @업적년월  
           AND 계약구분정보 = 'C12'  --C12(증액)
           AND 기본수당수수료 + 수금수당수수료 < 0
  END
  ELSE IF (@테이블명 = 'RAW_메트라이프생명_증번별')
  BEGIN
        --메트라이프생명 (승환구분코드 = A,B)    계약구분정보를 승환(C11) 수정
        UPDATE RAW_메트라이프생명_증번별
		   SET 계약구분정보 = 'C11'		-- 승환
         WHERE 업적년월 = @업적년월  
           AND 승환구분코드 IN ('A','B')
		   AND 계약상세상태명 = '정상'
		   --AND 환수SC > 0		-- 2016.07.15 이희정 과장 추가

		-- 2016.07.15 이희정 과장 추가 (기존 TAMS 와 동일)
		UPDATE RAW_메트라이프생명_증번별
		   SET 계약구분정보 = 'C10'		-- 감액         
         WHERE 업적년월 = @업적년월
		   AND 승환구분코드 NOT IN ('A','B')
           --AND 계약상태명 = '정상'
		   AND 계약상세상태명 = '정상'
		   AND 승환구분코드 = ''
		   AND (환수SC > 0 OR 환수예상SC금액 > 0)

		-- 2016.12.06 김선숙 추가 (기존 TAMS 와 동일)
		UPDATE RAW_메트라이프생명_증번별
		   SET 계약구분정보 = 'C09'		-- 부활         
         WHERE 업적년월 = @업적년월
		   AND 계약상세상태명 = '정상'
		   AND 부활SC > 0


		-- 2016.07.15 이희정 과장 추가 (기존 TAMS 와 동일)
		-- 2016.10.27 이희정 과장 삭제 요청 반영
		--UPDATE RAW_메트라이프생명_증번별
		--   SET 계약구분정보 = 'C08'		-- 환수         
        -- WHERE 업적년월 = @업적년월
		--   AND 승환구분코드 NOT IN ('A','B')
        --   AND 계약상태명 <> '정상'
		--   AND 계약상세상태명 <> '정상'
		--   AND 승환구분코드 <> ''
		--   AND 환수SC <= 0

  END
  ELSE IF (@테이블명 = 'RAW_삼성화재_계약건별실적')
  BEGIN
        --0.임시테이블 생성		
		SELECT 증권번호, 회차, SUM(커미션) AS 커미션
		  INTO #임시증번별
		  FROM RAW_삼성화재_계약건별실적       
         WHERE 업적년월 = @업적년월  
           AND LEFT(증권번호, 1) IN ('5','6', 'P')
         GROUP BY 증권번호, 회차

        --1.삼성화재 (증권번호 5,6번 AND 커미션합 >= 0 -> 유지(C02), 커미션합 < 0 -> 환수(C08)) 
        UPDATE A
		   SET 계약구분정보 = (CASE WHEN B.커미션 >= 0 THEN 'C02' ELSE 'C08' END)
		  FROM RAW_삼성화재_계약건별실적 A
		       INNER JOIN #임시증번별 B ON A.증권번호 = B.증권번호 AND A.회차 = B.회차
         WHERE A.업적년월 = @업적년월
           AND LEFT(A.증권번호, 1) IN ('5','6', 'P')
		   
        --2.삼성화재 (장기계약상태 = '부활' -> 부활) 
        UPDATE RAW_삼성화재_계약건별실적
		   SET 계약구분정보 = (CASE WHEN 장기계약상태 = '부활' THEN 'C09' --C09(부활)
		                            WHEN 장기계약상태 = '실효' THEN 'C08' --C08(환수)
		                            END) 
         WHERE 업적년월 = @업적년월  
		   AND 장기계약상태 IN ('실효','부활')
           AND LEFT(증권번호, 1) IN ('5','6', 'P')

        --3.삼성화재 (증권번호 8,9번 -> 일반) 
        UPDATE RAW_삼성화재_계약건별실적
		   SET 계약구분정보 = 'C13'
		       ,계약상세정보 = '일반/화재'
			   ,회차 = 1
         WHERE 업적년월 = @업적년월  
           AND LEFT(증권번호, 1) IN ('8','9')

        --4.삼성화재 (증권번호 1번 -> 자동차) 
        UPDATE RAW_삼성화재_계약건별실적
		   SET 계약구분정보 = 'CAR'
		       ,계약상세정보 = '자동차'
			   ,회차 = 1
         WHERE 업적년월 = @업적년월  
           AND LEFT(증권번호, 1) = '1'

        DROP TABLE #임시증번별;
  END

  --2017.10월 업적분부터 적용됨 (※ 2017.11.24 백성흠 추가)
  ELSE IF (@테이블명 = 'RAW_삼성화재_종합')
  BEGIN
        --0.임시테이블 생성		
		SELECT 증권번호, 회차, SUM(커미션계) AS 커미션
		  INTO #임시증번별_종합
		  FROM RAW_삼성화재_종합 (NOLOCK)       
         WHERE 업적년월 = @업적년월  
           AND LEFT(증권번호, 1) IN ('5','6', 'P')
         GROUP BY 증권번호, 회차

        --1.삼성화재 (증권번호 5,6번 AND 커미션합 >= 0 -> 유지(C02), 커미션합 < 0 -> 환수(C08)) 
        UPDATE A
		   SET 계약구분정보 = (CASE WHEN B.커미션 >= 0 THEN 'C02' ELSE 'C08' END)
		  FROM RAW_삼성화재_종합 A
		       INNER JOIN #임시증번별_종합 B ON A.증권번호 = B.증권번호 AND A.회차 = B.회차
         WHERE A.업적년월 = @업적년월
           AND LEFT(A.증권번호, 1) IN ('5','6', 'P')
		   
        --2.삼성화재 (장기계약상태 = '부활' -> 부활) 
        UPDATE RAW_삼성화재_종합
		   SET 계약구분정보 = (CASE WHEN 계약상태 = '부활' THEN 'C09' --C09(부활)
		                            WHEN 계약상태 = '실효' THEN 'C08' --C08(환수)
		                            END) 
         WHERE 업적년월 = @업적년월  
		   AND 계약상태 IN ('실효','부활')
           AND LEFT(증권번호, 1) IN ('5','6', 'P')

        --3.삼성화재 (증권번호 8,9번 -> 일반) 
		--일반건은 회차 의미가 없으므로 무조건 회차 = 1 처리함
        UPDATE RAW_삼성화재_종합
		   SET 계약구분정보 = 'C13'
		       ,계약상세정보 = '일반/화재'
			   ,회차 = 1
         WHERE 업적년월 = @업적년월  
           AND LEFT(증권번호, 1) IN ('8','9')

        --4.삼성화재 (증권번호 1번 -> 자동차) 
		--자동차건은 회차 의미가 없으므로 무조건 회차 = 1 처리함
        UPDATE RAW_삼성화재_종합
		   SET 계약구분정보 = 'CAR'
		       ,계약상세정보 = '자동차'
			   ,회차 = 1
         WHERE 업적년월 = @업적년월  
           AND LEFT(증권번호, 1) = '1'

        --5.삼성화재 (장기계약상태 = '신계약' -> 신게약) 
        UPDATE RAW_삼성화재_종합
		   SET 계약구분정보 = 'C01'
		      ,회차 = 1
         WHERE 업적년월 = @업적년월  
		   AND 계약상태 = '신계약'
		   AND 계약구분정보 = 'C02'
           AND LEFT(증권번호, 1) IN ('5','6', 'P')

        DROP TABLE #임시증번별_종합;
  END

  ELSE IF (@테이블명 IN ('RAW_메리츠화재_장기','RAW_메리츠화재_갱신유지보수'))
  BEGIN
        --[RAW_메리츠화재_장기, RAW_메리츠화재_갱신유지보수]  -> 영수보험료 < 0 -> C08(환수), 영수보험료 >= 0 -> C02(유지) 수정
       SET @본문 = ' UPDATE A '+
       			   '    SET 계약구분정보 = (CASE WHEN 영수보험료 >= 0 THEN ''C02'' ELSE ''C08'' END) '+
        		   '   FROM '+@테이블명+' A '+      			   
        		   '  WHERE A.업적년월 = '''+@업적년월+'''  '
            
       EXEC(@본문);
  END

  ELSE IF (@테이블명 = 'RAW_농협손보_건별수수료')
  BEGIN
        --1.농협손보 (일반 설정) 
        UPDATE RAW_농협손보_건별수수료
		   SET 계약구분정보 = 'C13'
		       ,계약상세정보 = '일반/화재'
			   ,회차 = 1
         WHERE 업적년월 = @업적년월  
           AND 계약구분 = '일반'
  END

  /**********************************************************************
                   한화손보 계약상태 매칭(시작) 
  --9.[RAW_한화손보_계약관리, RAW_한화손보_고객관리]  
      => 입금원인코드명, 입금세부원인코드명,계약상태코드명 -> 계약상태값 매칭해야 함. 
   ※ MFS GA : 전산에서 다운 받은 양식을 사용함으로 아래 로직 사용할 수 없음(2019.02.08 백성흠)
   **********************************************************************/
  /*
  ELSE IF (@테이블명 = 'RAW_한화손보_계약관리')
  BEGIN
        UPDATE RAW_한화손보_계약관리
		   SET 계약구분정보 = 'C09' --C09(부활)
         WHERE 업적년월 = @업적년월
		   AND 입금원인코드명     = '부활' 
	       AND 입금세부원인코드명 = '정상(신규/분납)'	       
		   ;
  END

  ELSE IF (@테이블명 = 'RAW_한화손보_고객관리')
  BEGIN
        UPDATE RAW_한화손보_고객관리
		   SET 계약구분정보 = 'C09' --C09(부활)
         WHERE 업적년월 = @업적년월
		   AND 입금원인코드명     = '부활' 
	       AND 입금세부원인코드명 = '정상(신규/분납)'
		   ;
  END
  */
  /**********************************************************************
                   한화손보 계약상태 매칭(끝) 
   **********************************************************************/

  ELSE IF (@테이블명 = 'RAW_현대해상_비례')
  BEGIN
        --1.일반
        UPDATE RAW_현대해상_비례
		   SET 계약구분정보 = 'C13'
		       ,계약상세정보 = '일반/화재'
			   ,회차 = 1
         WHERE 업적년월 = @업적년월
		   AND LEFT(증권번호,1) IN ('F','S')
		   ;
		
		--2.자동차
        UPDATE RAW_현대해상_비례
		   SET 계약구분정보 = 'CAR'
		       ,계약상세정보 = '자동차'   
			   ,회차 = 1
         WHERE 업적년월 = @업적년월
		   AND LEFT(증권번호,1) = 'M'
		   ;
  END

  ELSE IF (@테이블명 = 'RAW_현대해상_환산유효실적건별')
  BEGIN
        --1.일반/화재 설정
        UPDATE RAW_현대해상_환산유효실적건별
		   SET 계약구분정보 = 'C13'
		       ,계약상세정보 = '일반/화재'
			   ,회차 = 1
         WHERE 업적년월 = @업적년월
		   AND LEFT(증권번호,1) IN ('F','S')
		   ;
		
		--2.자동차 설정   	          
        UPDATE RAW_현대해상_환산유효실적건별
		   SET 계약구분정보 = 'CAR'
		       ,계약상세정보 = '자동차'
			   ,회차 = 1
         WHERE 업적년월 = @업적년월
		   AND LEFT(증권번호,1) = 'M'
		   ;
  END

  ELSE IF (@테이블명 = 'RAW_KB생명_성적기초')
  BEGIN
        UPDATE RAW_KB생명_성적기초
		   SET 계약구분정보 = 'C02' --
         WHERE 업적년월 = @업적년월
		   AND 정산성적 = 0
		   AND 계약구분정보 = 'C09'
		   ;
  END

  /**********************************************************************
                   흥국생명 계약상태 매칭(시작) 
   **********************************************************************/
  ELSE IF (@테이블명 = 'RAW_흥국생명_당월기계약')
  BEGIN
        UPDATE RAW_흥국생명_당월기계약
		   SET 계약구분정보 = 'C08' --환수
         WHERE 업적년월 = @업적년월
		   AND 계약상태 = '정상'
		   AND 기타환수수수료 < 0
		   ;

		UPDATE RAW_흥국생명_당월기계약
		   SET 계약구분정보 = 'C02' --유지
         WHERE 업적년월 = @업적년월
		   AND 계약상태 = '81'
		   AND 당월계약관리수수료 > 0
		   ;
  END
  ELSE IF (@테이블명 = 'RAW_흥국생명_건별환수성적')
  BEGIN
        --12-2. [RAW_흥국생명_건별환수성적]	-> 계약상태 IN (청철,해지,품보) ==> 무효해지(C15)반영
        UPDATE RAW_흥국생명_건별환수성적
		   SET 계약구분정보 = 'C15' --무효해지
         WHERE 업적년월 = @업적년월
		   AND  LTRIM(RTRIM(계약상태)) IN ('청철','해지','품보')
		   ;
  END
    
  /**********************************************************************
                   동양생명 계약상태 매칭(시작) 
   **********************************************************************/
  ELSE IF (@테이블명 = 'RAW_동양생명_월별환수')
  BEGIN
       --1.감액(C10) 반영
        UPDATE RAW_동양생명_월별환수
		   SET 계약구분정보 = 'C10' --감액
         WHERE 업적년월 = @업적년월
		   AND 주특약감액여부 NOT IN ('1000','')
		   ;

       --2.무효해지(C15) 반영
        UPDATE RAW_동양생명_월별환수
		   SET 계약구분정보 = 'C15' --무효해지
         WHERE 업적년월 = @업적년월
		   AND (LTRIM(RTRIM(환수사유)) LIKE '%무효해지%' OR LTRIM(RTRIM(환수사유)) LIKE '%무효,해지%')
		   ;
  END
   

   /**********************************************************************
                   현대라이프 계약상태 매칭(시작) 
   **********************************************************************/
  ELSE IF (@테이블명 = 'RAW_현대라이프_환수부활')
  BEGIN
        UPDATE RAW_현대라이프_환수부활
		   SET 계약구분정보 = 'C09' --부활
         WHERE 업적년월 = @업적년월
		   AND 환수내용 = '부활'
		   ;

		   
		UPDATE RAW_현대라이프_환수부활
		   SET 계약구분정보 = 'C08' --환수
         WHERE 업적년월 = @업적년월
		   AND 환수내용 = '감액/특약소멸'
		   ;
  END

     /**********************************************************************
                   AIA생명 계약상태 매칭(시작) 
   **********************************************************************/
  ELSE IF (@테이블명 = 'RAW_AIA생명_성과보너스')
  BEGIN
        UPDATE RAW_AIA생명_성과보너스
		   SET 계약구분정보 = 'C08' --환수
         WHERE 업적년월 = @업적년월
		   AND 계약상태 = '정상계약의 해약'
		   ;

  END
  

  --1.예외상황-1 ---------------------------------------------------------//끝


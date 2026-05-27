
/***************************************************************
-- 작성일	:	2016.05.15
-- 작성자	:	B.S.H
-- 설명		:	P_FPInComeCalcDataPgm_지급수수료_FP정산계산_통합

-- 변경이력	:	
-- 참고사항	: IS_ACCCOMPANY -> 점포마스터, HU_PERSON -> 사원마스터

-- 순서
-- PROC : EXEC [GaSysII]..[P_FPInComeCalcDataPgm_지급수수료_FP정산계산_통합] '201603', 'ISR105', '0000000001', '0', '36', '20100101', '20160331', '03', 'INS','ADMIN'

-- Drop Proc [P_FPInComeCalcDataPgm_지급수수료_FP정산계산_통합]
***************************************************************/

CREATE PROCEDURE [dbo].[P_FPInComeCalcDataPgm_지급수수료_FP정산계산_통합]
 @업적년월        VARCHAR(6),
 @보험사코드	  VARCHAR(10),
 @점포코드   	  VARCHAR(10),  --작업할 점포(회사 : 0000000001)
 @시작회차		  VARCHAR(10) = '0',--SMALLINT,      
 @종료회차		  VARCHAR(10) = '' ,--SMALLINT, 
 @계약시작일자	  VARCHAR(8),
 @계약종료일자	  VARCHAR(8),
 @작업구분	      VARCHAR(10),   --[FP수수료 정산자료(본사) 화면에서의 TAB 번호 사용] 01:신계약/유지, 02:환수, 03:부활, 04:일반/화재/일시납, 05:자동차, 06:엑셀자료
 @작업내용	      VARCHAR(10),   --INS(자료생성), DEL(자료삭제)
 @작업자	      VARCHAR(10)		
AS  

SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  

DECLARE 
  @보험사명	  AS VARCHAR(50)   = '',
  @SQL01      AS VARCHAR(3000) = ''

BEGIN

  IF @점포코드 = '0000000001' SET @점포코드 = ''

	--마감여부 체크
/*	
	IF @마감년월 <= '201604'
    BEGIN
		RAISERROR('수수료 집계가 마감되어 계산할 수 없습니다...',16, 1, '', '', '')
		RETURN
	END
*/	

    IF @작업내용 = 'DEL'  --자료삭제
	    BEGIN
             IF @작업구분 = '00' --00:전체
                BEGIN
				     --01:신계약/유지
                     DELETE FROM FAV5_PREMIUM_PAYDATA_LONGSHORT
			  	      WHERE ACCYYMM = @업적년월
                        AND CD_BRANCH LIKE @점포코드+'%'
                        AND ISRCORPCD = @보험사코드
						;

                     --02:환수
                     DELETE FROM FAV5_PREMIUM_RETURNDATA_LONGSHORT 
		              WHERE ACCYYMM = @업적년월
	                    AND CD_BRANCH LIKE @점포코드+'%'
	                    AND ISRCORPCD = @보험사코드
		                ;
                     
					 --03:부활
                     DELETE FROM FAV5_PREMIUM_REPAYDATA_LONGSHORT
		              WHERE ACCYYMM = @업적년월
	                    AND CD_BRANCH LIKE @점포코드+'%'
	                    AND ISRCORPCD = @보험사코드
		                ;
                END
			 ELSE IF @작업구분 = '01'    --01:신계약/유지
                BEGIN
                     DELETE FROM FAV5_PREMIUM_PAYDATA_LONGSHORT
			  	      WHERE ACCYYMM = @업적년월
                        AND CD_BRANCH LIKE @점포코드+'%'
                        AND ISRCORPCD    = @보험사코드
						AND LONGSHORT_GB = 'S01'     --S01(장기), S02(일반/화재/일시납)
						;
                END
			 ELSE IF @작업구분 = '02'    --02:환수
                BEGIN
                     DELETE FROM FAV5_PREMIUM_RETURNDATA_LONGSHORT 
		              WHERE ACCYYMM = @업적년월
	                    AND CD_BRANCH LIKE @점포코드+'%'	   
	                    AND ISRCORPCD    = @보험사코드
		                AND LONGSHORT_GB = 'S01'     --S01(장기), S02(일반/화재/일시납)
						;
                END
			 ELSE IF @작업구분 = '03'    --03:부활
                BEGIN
                      DELETE FROM FAV5_PREMIUM_REPAYDATA_LONGSHORT
		               WHERE ACCYYMM = @업적년월
	                     AND CD_BRANCH LIKE @점포코드+'%'
	                     AND ISRCORPCD    = @보험사코드
		                 AND LONGSHORT_GB = 'S01'    --S01(장기), S02(일반/화재/일시납)
						 ;
                END
			 ELSE IF @작업구분 = '04'    --04:일반/화재/일시납, 05:자동차, 06:엑셀자료 
                BEGIN
				     --01:신계약/유지
                     DELETE FROM FAV5_PREMIUM_PAYDATA_LONGSHORT
			  	      WHERE ACCYYMM = @업적년월
                        AND CD_BRANCH LIKE @점포코드+'%'
                        AND ISRCORPCD    = @보험사코드
						AND LONGSHORT_GB = 'S02'     --S01(장기), S02(일반/화재/일시납)
						;

                     --02:환수
                     DELETE FROM FAV5_PREMIUM_RETURNDATA_LONGSHORT 
		              WHERE ACCYYMM = @업적년월
	                    AND CD_BRANCH LIKE @점포코드+'%'
	                    AND ISRCORPCD   = @보험사코드
						AND LONGSHORT_GB = 'S02'     --S01(장기), S02(일반/화재/일시납)
		                ;
                     
					 --03:부활
                     DELETE FROM FAV5_PREMIUM_REPAYDATA_LONGSHORT
		              WHERE ACCYYMM = @업적년월
	                    AND CD_BRANCH LIKE @점포코드+'%'
	                    AND ISRCORPCD    = @보험사코드
						AND LONGSHORT_GB = 'S02'     --S01(장기), S02(일반/화재/일시납)
		                ;
                END
             
			 --05:자동차, 06:엑셀자료  선택시 해당 TARGET TABLE DELETE LOGIC ADD (※ 2016.05.21 백성흠)
			 -----------------------------------------------------------------------------------------------//시작

			 -----------------------------------------------------------------------------------------------//끝
	    END
	ELSE
	    BEGIN
             --원수사코드, 원수사명 설정
             ---------------------------------------------------------------------//START
			 SET @보험사명 = (SELECT LTRIM(RTRIM(STR_RELATION10)) from SY_HRCODE WHERE CD_CODE <> '*' AND CL_CODE = 'IS01' AND CD_CODE = @보험사코드)
             ---------------------------------------------------------------------//END
	         
   	         
	         --1.원수사별 지사수수료 건별생성
             -----------------------------------------------------------------------------------------------------------------------//시작
             -- 신계약/유지 PROC : EXEC [GaSysII]..[P_FPInComeCalcDataPgm_KDB생명_기초생성] '201603', '0000000001', 0, 36, '20100101', '20160331', '01','ADMIN'
             -- 환수        PROC : EXEC [GaSysII]..[P_FPInComeCalcDataPgm_KDB생명_기초생성] '201603', '0000000001', 0, 36, '20100101', '20160331', '02','ADMIN'
             -- 부활        PROC : EXEC [GaSysII]..[P_FPInComeCalcDataPgm_KDB생명_기초생성] '201603', '0000000001', 0, 36, '20100101', '20160331', '03','ADMIN'
             SET @SQL01 = 'P_FPInComeCalcDataPgm_'+ @보험사명 + '_기초생성'+ ' '''+@업적년월+''''+','+''''+@점포코드+''''+','+@시작회차+','+@종료회차+','+''''+@계약시작일자+''''+','+''''+@계약종료일자+''''+','+''''+@작업구분+''''+','+''''+@작업자+'''';
             
             EXEC(@SQL01);	
             -----------------------------------------------------------------------------------------------------------------------//끝
	    END
END




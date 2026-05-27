

/******************************************************
-- 작성일	:	2019.05.03
-- 작성자	:	B.S.H
-- 설명		:	엑셀 업로드 화면 

-- 변경이력	: 
-- 참고사항	: 
     1.기타수수료 : RAW_기타수수료_엑셀 -> Pay_지급수수료_수수료합계(작업구분 = '예외기타')
	 2.기타수수료 : RAW_기타수수료_엑셀 -> Pay_지급수수료_수수료합계(작업구분 = '예외기타')

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_지급수수료_예외처리_기타수수료_저장

-- EXEC P_지급수수료_예외처리_기타수수료_저장 '201901','ADMIN'
*******************************************************/
CREATE PROCEDURE [dbo].[P_지급수수료_예외처리_기타수수료_저장]
  @지급년월	      AS VARCHAR(6)  = '' 
 ,@등록사원코드	  AS VARCHAR(10) = ''
AS
BEGIN

CREATE TABLE #임시기타(
 사원코드      VARCHAR(10) NULL,
 수수료코드    VARCHAR(10) NULL,
 보험사코드    VARCHAR(10) NULL, 
 수수료명      VARCHAR(50) NULL,
 지급액        NUMERIC(18,0) DEFAULT 0
)
	
	SET NOCOUNT ON;
		
	     /******************************************************
	                      항목별 저장 (시작)
		 *******************************************************/
		 --1.기타수당
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '기타', ISNULL(기타,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(기타,0) <> 0
		  
		 --2.수금수당
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '수금수당', ISNULL(수금수당,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(수금수당,0) <> 0

		 --3.경상비
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '경상비', ISNULL(경상비,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(경상비,0) <> 0

		 --4.FPTC
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, 'FPTC', ISNULL(FPTC,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(FPTC,0) <> 0

		 --5.교육수당
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'HR00003' AS 수수료코드, 'ISR112' AS 보험사코드, '교육수당', ISNULL(교육수당,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(교육수당,0) <> 0

         --시책 저장
		 ------------------------------------------------------//시작
		 --6.KB손보시책
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR201' AS 보험사코드, '시책', ISNULL(KB손보시책,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(KB손보시책,0) <> 0

		 --7.동부화재시책
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR202' AS 보험사코드, '시책', ISNULL(동부화재시책,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(동부화재시책,0) <> 0

		 --8.삼성화재시책
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR210' AS 보험사코드, '시책', ISNULL(삼성화재시책,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(삼성화재시책,0) <> 0

		 --9.현대해상시책
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR207' AS 보험사코드, '시책', ISNULL(현대해상시책,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(현대해상시책,0) <> 0

		 --10.메리츠화재시책
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR205' AS 보험사코드, '시책', ISNULL(메리츠화재시책,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(메리츠화재시책,0) <> 0

		 --11.한화손보시책
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR206' AS 보험사코드, '시책', ISNULL(한화손보시책,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(한화손보시책,0) <> 0

		 --12.교보생명시책
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR101' AS 보험사코드, '시책', ISNULL(교보생명시책,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(교보생명시책,0) <> 0

		 --13.푸르덴셜생명시책
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR121' AS 보험사코드, '시책', ISNULL(푸르덴셜생명시책,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(푸르덴셜생명시책,0) <> 0

		 --14.한화생명시책
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR107' AS 보험사코드, '시책', ISNULL(한화생명시책,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(한화생명시책,0) <> 0

		 --15.동양생명시책
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR103' AS 보험사코드, '시책', ISNULL(동양생명시책,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(동양생명시책,0) <> 0

		 --16.삼성생명시책
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR108' AS 보험사코드, '시책', ISNULL(삼성생명시책,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(삼성생명시책,0) <> 0

		 --17.미래에셋시책
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR106' AS 보험사코드, '시책', ISNULL(미래에셋시책,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(미래에셋시책,0) <> 0
		 ------------------------------------------------------//끝

		 --18.Mentor_조직_육성_AA
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'MT00006' AS 수수료코드, 'ISR112' AS 보험사코드, 'Mentor 조직 육성 AA', ISNULL(Mentor_조직_육성_AA,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(Mentor_조직_육성_AA,0) <> 0

		 --19.복리후생
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '복리후생', ISNULL(복리후생,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(복리후생,0) <> 0

		 --20.강사료
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '강사료', ISNULL(강사료,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(강사료,0) <> 0

		 --21.FP추천수당
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'MT00007' AS 수수료코드, 'ISR112' AS 보험사코드, 'FP추천수당', ISNULL(FP추천수당,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(FP추천수당,0) <> 0

		 --22.Acting_MP_정착지원금  (※ MP Allowance 계산시  AMP정착지원금 받은 사원은 적립처리함)
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'MT00100' AS 수수료코드, 'ISR112' AS 보험사코드, 'Acting MP 정착지원금', ISNULL(Acting_MP_정착지원금,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(Acting_MP_정착지원금,0) <> 0
			
		 --23.손보수당조정
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '손보수당조정', ISNULL(손보수당조정,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(손보수당조정,0) <> 0

		 --24.GB
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, 'GB', ISNULL(GB,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(GB,0) <> 0

		 --25.TA
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, 'TA', ISNULL(TA,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(TA,0) <> 0

		 --26.CM_Initial_Payment
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'MT00019' AS 수수료코드, 'ISR112' AS 보험사코드, 'CM Initial Payment', ISNULL(CM_Initial_Payment,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(CM_Initial_Payment,0) <> 0

		 --27.CM_Acting_Bonus
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'MT00021' AS 수수료코드, 'ISR112' AS 보험사코드, 'CM Acting Bonus', ISNULL(CM_Acting_Bonus,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(CM_Acting_Bonus,0) <> 0

		 --28.CM_Override
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'MT00022' AS 수수료코드, 'ISR112' AS 보험사코드, 'CM Override', ISNULL(CM_Override,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(CM_Override,0) <> 0

		 --29.CM_최저활동비
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'MT00020' AS 수수료코드, 'ISR112' AS 보험사코드, 'CM 최저활동비', ISNULL(CM_최저활동비,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(CM_최저활동비,0) <> 0

		 --30.Acting_MP_Referral_Bonus (※ Spin-Off 일시금 계산시  [Acting MP Referral Bonus] 받은 사원은 Spin-Off 일시금 제외)
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'MT00101' AS 수수료코드, 'ISR112' AS 보험사코드, 'Acting MP Referral Bonus', ISNULL(Acting_MP_Referral_Bonus,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(Acting_MP_Referral_Bonus,0) <> 0

		 --31.MP자격수당
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'MT00008' AS 수수료코드, 'ISR112' AS 보험사코드, 'MP자격수당', ISNULL(MP자격수당,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(MP자격수당,0) <> 0

		 --32.Special_Subsidy
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'HR00004' AS 수수료코드, 'ISR112' AS 보험사코드, 'Special Subsidy', ISNULL(Special_Subsidy,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(Special_Subsidy,0) <> 0

		 --33.팀정착지원금
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '팀정착지원금', ISNULL(팀정착지원금,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(팀정착지원금,0) <> 0

		 --34.대체계약환수
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '대체계약환수', ISNULL(대체계약환수,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(대체계약환수,0) <> 0

		 --35.대체계약환수_유지커미션
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '대체계약환수_유지커미션', ISNULL(대체계약환수_유지커미션,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(대체계약환수_유지커미션,0) <> 0

		 --36.리쿠르팅프로모션지점경진
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '리쿠르팅프로모션지점경진', ISNULL(리쿠르팅프로모션지점경진,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(리쿠르팅프로모션지점경진,0) <> 0

		 --37.신인성과프로모션
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'HR00009' AS 수수료코드, 'ISR112' AS 보험사코드, '신인성과프로모션', ISNULL(신인성과프로모션,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(신인성과프로모션,0) <> 0

		 --38.미환수상환액
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '미환수상환액', ISNULL(미환수상환액,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(미환수상환액,0) <> 0

		 --39.수당지급보류
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '수당지급보류', ISNULL(수당지급보류,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(수당지급보류,0) <> 0

		 --40.시책비_환수
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '시책비 환수', ISNULL(시책비_환수,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(시책비_환수,0) <> 0

		 --41.MP활동지원비
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, 'MP활동지원비', ISNULL(MP활동지원비,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(MP활동지원비,0) <> 0

		 --42.Mentor자격수당
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'MT00004' AS 수수료코드, 'ISR112' AS 보험사코드, 'Mentor 자격수당', ISNULL(Mentor자격수당,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(Mentor자격수당,0) <> 0

		 --43.MB_분할환수
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, 'M.B 분할환수', ISNULL(MB_분할환수,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(MB_분할환수,0) <> 0

		 --44.정착지원수수료
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'HR00001' AS 수수료코드, 'ISR112' AS 보험사코드, '정착지원수수료', ISNULL(정착지원수수료,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(정착지원수수료,0) <> 0

		 --45.부임여비
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, '부임여비', ISNULL(부임여비,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(부임여비,0) <> 0

		 --46.Mentoring_Bonus추가지급
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, 'Mentoring Bonus추가지급', ISNULL(Mentoring_Bonus추가지급,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(Mentoring_Bonus추가지급,0) <> 0

		 --47.FP추천수당_분할환수
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, 'FP추천수당 분할환수', ISNULL(FP추천수당_분할환수,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(FP추천수당_분할환수,0) <> 0

		 --48.MP후보자_정착지원금
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, 'MP후보자 정착지원금', ISNULL(MP후보자_정착지원금,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(MP후보자_정착지원금,0) <> 0

		 --49.Special_Subsidy_Plus
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'HR00005' AS 수수료코드, 'ISR112' AS 보험사코드, 'Special Subsidy Plus', ISNULL(Special_Subsidy_Plus,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(Special_Subsidy_Plus,0) <> 0

		 --50.본부장활동비
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'HR00008' AS 수수료코드, 'ISR112' AS 보험사코드, '본부장활동비', ISNULL(본부장활동비,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(본부장활동비,0) <> 0

		 --51.동행월납Promotion
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'MT00018' AS 수수료코드, 'ISR112' AS 보험사코드, '동행월납Promotion', ISNULL(동행월납Promotion,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(동행월납Promotion,0) <> 0

		 --52.MP Override 2
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, 'MP Override 2', ISNULL(MP_Override2,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(MP_Override2,0) <> 0

		 --53.PB2추가지급 (2019.06월 지급수수료 생성)
		 INSERT #임시기타(사원코드,수수료코드,보험사코드,수수료명,지급액)
		 SELECT 사원코드,'' AS 수수료코드, 'ISR112' AS 보험사코드, 'PB II 추가지급', ISNULL(PB2추가지급,0)
		   FROM RAW_기타수수료_엑셀 (NOLOCK)
		  WHERE 지급년월 = @지급년월
		    AND ISNULL(PB2추가지급,0) <> 0
	     /******************************************************
	                      항목별 저장 (끝)
		 *******************************************************/	


	     /******************************************************
	                      최종 결과 저장 (시작)
		 *******************************************************/	
	     --1.자료 삭제
		 DELETE FROM Pay_지급수수료_수수료합계 WHERE 지급년월 = @지급년월 AND 작업구분 = '예외기타';
		 
	     --2.자료 저장
		 INSERT INTO Pay_지급수수료_수수료합계
		         (지급년월,수수료코드,사원코드,보험사코드,수수료명,작업구분,구분,지급액,비고,등록자,등록일자)
		 SELECT @지급년월,수수료코드,사원코드,보험사코드,수수료명
		        ,'예외기타' AS 작업구분
				,(CASE WHEN 지급액 >= 0 THEN '지급' ELSE '환수' END) AS 구분
				,지급액
				,'EXCEL' AS 비고
		        ,@등록사원코드
				,GETDATE()
		   FROM #임시기타
	     /******************************************************
	                      최종 결과 저장 (끝)
		 *******************************************************/	
END



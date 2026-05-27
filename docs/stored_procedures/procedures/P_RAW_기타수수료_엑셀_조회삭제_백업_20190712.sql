



/******************************************************
-- 작성일	:	2019.05.03
-- 작성자	:	B.S.H
-- 설명		:	엑셀 업로드 화면 

-- 변경이력	: 
-- 참고사항	: 
     1.TABLE : RAW_기타수수료_엑셀
	 2.엑셀업로드 : 기존 자료 삭제후 저장(UPDATE 없음)

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_RAW_기타수수료_엑셀_조회삭제

-- EXEC P_RAW_기타수수료_엑셀_조회삭제 'S','201901','','ADMIN'
*******************************************************/
CREATE PROCEDURE [dbo].[P_RAW_기타수수료_엑셀_조회삭제_백업_20190712]
  @MOD		      AS VARCHAR(2)  = ''   --S:조회, D:삭제
 ,@지급년월	      AS VARCHAR(6)  = '' 
 ,@사원코드	      AS VARCHAR(10) = ''
 ,@등록사원코드	  AS VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	
	--1.삭제시
	IF @MOD = 'D'
	BEGIN
		 DELETE FROM RAW_기타수수료_엑셀 WHERE 지급년월 = @지급년월;

		 --예외처리(기타수수료) 삭제
		 DELETE FROM Pay_지급수수료_수수료합계 WHERE 지급년월 = @지급년월 AND 작업구분 = '예외기타';

	END

	--2.조회시
	ELSE IF @MOD = 'S'
	BEGIN
		 SELECT A.지급년월
		       ,A.사원코드,B.사원명

               ,기타, 수금수당, 경상비, FPTC, 교육수당, KB손보시책, 동부화재시책, 삼성화재시책, 현대해상시책, 메리츠화재시책, 한화손보시책
               ,Mentor_조직_육성_AA, 복리후생, 강사료, FP추천수당, Acting_MP_정착지원금, 교보생명시책, 푸르덴셜생명시책, 한화생명시책, 동양생명시책, 삼성생명시책, 미래에셋시책
               ,손보수당조정, GB, TA, CM_Initial_Payment, CM_Acting_Bonus, CM_Override, CM_최저활동비, Acting_MP_Referral_Bonus, MP자격수당, Special_Subsidy, 팀정착지원금, 대체계약환수
               ,대체계약환수_유지커미션, 리쿠르팅프로모션지점경진, 신인성과프로모션, 미환수상환액, 수당지급보류, 시책비_환수, MP활동지원비, Mentor자격수당, MB_분할환수
               ,정착지원수수료, 부임여비, Mentoring_Bonus추가지급, FP추천수당_분할환수, MP후보자_정착지원금, Special_Subsidy_Plus, 본부장활동비
			   ,동행월납Promotion,MP_Override2,PB2추가지급
			   ,A.등록자,C.사원명 AS 등록자명
               ,A.등록일자
		   FROM RAW_기타수수료_엑셀 A (NOLOCK)
		        INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
				LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.등록자 = C.사원코드
		  WHERE A.지급년월 = @지급년월
		    AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
			    = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
          ORDER BY A.사원코드
		  ;
	END
   
END








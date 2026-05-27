



/******************************************************
-- 작성일	:	2019.05.03
-- 작성자	:	B.S.H
-- 설명		:	엑셀 업로드 화면 

-- 변경이력	: 
-- 참고사항	: 
     1.TABLE : RAW_조서상선지급_엑셀  <-기존 (RAW_조서상선지급생보_엑셀+RAW_조서상선지급손보_엑셀)
	 2.엑셀업로드 : 기존 자료 삭제후 저장(UPDATE 없음)

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_RAW_조서상선지급_엑셀_조회삭제

-- EXEC P_RAW_조서상선지급_엑셀_조회삭제 'S','201901','','ADMIN'
*******************************************************/
CREATE PROCEDURE [dbo].[P_RAW_조서상선지급_엑셀_조회삭제]
  @MOD		               AS VARCHAR(2)
 ,@지급년월	               AS VARCHAR(6)  = '' 
 ,@사원코드	               AS VARCHAR(10) = ''
 ,@등록사원코드	           AS VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	
	--1.삭제시
	IF @MOD = 'D'
	BEGIN
		 DELETE FROM RAW_조서상선지급_엑셀 WHERE 지급년월 = @지급년월;

		 --10002(조서상선지급(생보)),10003(조서상선지급(손보))
		 DELETE FROM Pay_지급수수료_예외처리_지급공제 WHERE 지급년월 = @지급년월 AND 구분코드 <> '10001'; 
	END

	--2.조회시
	ELSE IF @MOD = 'S'
	BEGIN
		 SELECT A.지급년월
		       ,A.사원코드,B.사원명
		       
               ,A.장례서비스,A.장기위촉시상품,A.Fast_Start,A.MET_1810_캠페인,A.푸르덴셜생명,A.한화생명,A.건강검진,A.리쿠르팅지원,A.동양생명,A.삼성생명
               ,A.창립기념,A.Acting_MP,A.강사료,A.출장비,A.미래에셋,A.MMC,A.복리후생,A.Special_Subsidy,A.w_challenge,A.ActingMP_정착지원금
			   ,A.MDRT,A.Agency_Growth_Promotion,A.PB적립금,A.소비자보호_우수지점

			   ,A.KB손보,A.동부화재,A.메리츠화재,A.한화손보,A.현대해상,A.삼성화재  --손보

			   ,A.등록자,C.사원명 AS 등록자명
               ,A.등록일자
		   FROM RAW_조서상선지급_엑셀 A (NOLOCK)
		        INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
				LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.등록자 = C.사원코드
		  WHERE A.지급년월 = @지급년월
		    AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
			    = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
          ORDER BY A.사원코드
		  ;
	END
   
END







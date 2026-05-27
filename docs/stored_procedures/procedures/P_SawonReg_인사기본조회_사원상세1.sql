-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.03
-- Description:	인사기본 등록/조회 - 상세정보1
-- SELECT 생보수금사원코드, 손보수금사원코드, 사원코드 from 사원_해촉자관리
-- exec P_SawonReg_인사기본조회_사원상세1 'M000292'
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonReg_인사기본조회_사원상세1]
@사원코드		AS VARCHAR(10)

AS
DECLARE @YYYY1      AS  NVARCHAR(4)
,       @YYYY2      AS  NVARCHAR(4)
;
BEGIN

	SET NOCOUNT ON;

	--음력으로 현재년도 조회
	SET @YYYY1 = LEFT(REPLACE(dbo.UFN_GET_LunarToSolar(SUBSTRING(CONVERT(NVARCHAR(8), GETDATE(), 112),1,4),1),'.','-'), 4);
	SET @YYYY2 = LEFT(REPLACE(SUBSTRING(CONVERT(NVARCHAR(8), GETDATE(), 112),1,4),'.','-'), 4);

	SELECT	A.사원코드											AS 사원코드
	,		본적												AS 본적
	,		직통전화											AS 직통전화
	,		전화번호1											AS 전화번호1
	,		전화번호2											AS 전화번호2
	,		전화번호3											AS 전화번호3
	,		휴대전화											AS 휴대전화
	,		휴대전화1											AS 휴대전화1
	,		휴대전화2											AS 휴대전화2
	,		휴대전화3											AS 휴대전화3
	,		자택번호											AS 자택번호
	,		비상연락번호1										AS 비상연락번호1
	,		비상연락번호2										AS 비상연락번호2
	,		비상연락번호3										AS 비상연락번호3
	,		A.생년월일											AS 생년월일
	,		음양력구분_HU48										AS 음양력구분
	,		윤달여부											AS 윤달여부
	,		REPLACE(
			CASE	WHEN ISDATE(a.생년월일) = 1
			THEN
				CASE	WHEN ISNULL(a.음양력구분_HU48, '1') = '1'
						THEN
							REPLACE((@YYYY2 + '-' + SUBSTRING(a.생년월일,5,2) + '-' + SUBSTRING(a.생년월일,7,2)),'--','')
						ELSE
							CASE	WHEN LEFT(REPLACE(dbo.UFN_GET_LunarToSolar2(@YYYY1+SUBSTRING(a.생년월일,5,4),0,ISNULL(A.윤달여부, 0)),'.','-'), 4) <> @YYYY2
									THEN
										REPLACE(dbo.UFN_GET_LunarToSolar2(@YYYY2+SUBSTRING(a.생년월일,5,4),0,ISNULL(A.윤달여부, 0)),'.','-')
									ELSE
										REPLACE(dbo.UFN_GET_LunarToSolar2(@YYYY1+SUBSTRING(a.생년월일,5,4),0,ISNULL(A.윤달여부, 0)),'.','-')
									END
						END
			ELSE
				''
			END, '-', '')										AS 양력변환
	,		취미												AS 취미
	,		특기												AS 특기
	,		SY.결혼여부											AS 결혼여부
	,		결혼기념일											AS 결혼기념일
	,		가족남												AS 가족남
	,		가족녀												AS 가족녀
	,		가족째												AS 가족째
	,		주택구분_HU03										AS 주택구분_HU03
	,		종교구분_HU55										AS 종교구분_HU55
	,		신장												AS 신장
	,		체중												AS 체중
	,		좌시력												AS 좌시력
	,		우시력												AS 우시력
	,		영업형태											AS 영업형태
	--,		A.보훈취업형태_HU67									AS 보훈취업형태_HU67
	,		A.추천인명											AS 추천인명
	,		A.추천인관계										AS 추천인관계
	,		A.특기사항											AS 특기사항
	,		A.주차비공제										AS 주차비공제
	,		A.사우회비											AS 사우회비
	,		A.보험경력											AS 보험경력
	,		A.생보유자격여부									AS 생보유자격여부
	,		A.손보유자격여부									AS 손보유자격여부
	,		A.특별위촉여부										AS 특별위촉여부
	,		모경동여부											AS 모경동여부
	,		CASE	WHEN ISNULL(A.내근여부, '') = ''
					THEN
						'F'
					ELSE
						A.내근여부
					END											AS 내근여부
	,		CASE	WHEN ISNULL(SY.사대보험가입여부, '') = ''
					THEN
						'F'
					ELSE
						SY.사대보험가입여부
					END											AS 사대보험가입여부
	,		SY.사대보험가입일자									AS 사대보험가입일자
	,		CASE	WHEN ISNULL(SY.장애인여부, '') = ''
					THEN
						'F'
					ELSE
						SY.장애인여부
					END											AS 장애인여부
	,		장애인구분_HU58										AS 장애인구분_HU58
	,		SY.장애등급 										    AS 장애등급 
	,		장애내용											AS 장애내용
	,		CASE	WHEN ISNULL(고용촉진대상자여부, '') = ''
					THEN
						'F'
					ELSE
						고용촉진대상자여부
					END											AS 고용촉진대상자여부
	,		ISNULL(A.연차, 0)										AS 연차일수

	,		도입자사번											AS 도입자사번
	,		도입자소속											AS 도입자소속 
	,		경력증명서제출일									AS 경력증명서제출일
	,		a.수수료지사장여부									AS 수수료지사장여부

	,       SY.특수형태근로자산재
	,       SY.개명여부
	,       SY.개명전_사원명

	,		A.등록사원코드										AS 등록사원코드
	,		A.등록일자											AS 등록일자
	,		A.수정사원코드										AS 수정사원코드
	,		A.수정일자											AS 수정일자
	,		MO.사원명											AS 수정사원명
--	,      H01.협회등록일자 as 생보_협회등록일
--		 , H02.협회등록일자 as 손보_협회등록일
--        , H03.협회등록일자 as 생보_3보등록일
--        , H04.협회등록일자 as 손보_3보등록일

		 , HH01.보수교육시작일 as 생보_교육시작일,    HH01.보수교육종료일 as 생보_교육종료일,    HH01.보수교육이수여부 as 생보_이수여부
		 , HH02.보수교육시작일 as 손보_교육시작일,    HH02.보수교육종료일 as 손보_교육종료일,    HH02.보수교육이수여부 as 손보_이수여부
		 , HH03.보수교육시작일 as 생보_3보교육시작일, HH03.보수교육종료일 as 생보_3보교육종료일, HH03.보수교육이수여부 as 생보_3보이수여부
		 , HH04.보수교육시작일 as 손보_3보교육시작일, HH04.보수교육종료일 as 손보_3보교육종료일, HH04.보수교육이수여부 as 손보_3보이수여부 

		 , SY.손보사자격 AS 손보협회_자격
		 , SY.생보사자격 AS 생보협회_자격
		 
		 , SY.손보협회보험사 AS 손보협회보험사코드
		 , SY.생보협회보험사 AS 생보협회보험사코드
		 
		 , SY.손보협회등록일자 AS 손보협회_등록일자
		 , SY.생보협회등록일자 AS 생보협회_등록일자
		 , SY.손보협회말소일자
		 , SY.생보협회말소일자
		 
		 , SY.손보협회경력여부 AS 손보협회_신청여부
		 , SY.생보협회경력여부 AS 생보협회_신청여부

		 , HG.생보수금사원코드
		 , HG1.사원명 AS 생보수금사원명
		 , HG.손보수금사원코드
		 , HG2.사원명 AS 손보수금사원명
		 , 소득구분											AS 소득구분
		 , A.소득구분_근로소득								AS 소득구분_근로소득
		 , A.소득구분_사업소득								AS 소득구분_사업소득
		 , A.소득구분_기타소득								AS 소득구분_기타소득
		 , A.소득구분_입력항목								AS 소득구분_입력항목
		 , A.외국인_체류코드								AS 외국인_체류코드

		 , A.영업게시일
		 , A.지급방법
		 , A.적립비율
		 , A.로그인가능여부
		 
	FROM	사원_상세1 AS A (NOLOCK)
	left outer join 사원_생손보협회등록말소이력 H01(nolock) on A.사원코드 = H01.사원코드 and H01.협회구분 = 'H01'  -- 생보
	left outer join 사원_생손보협회등록말소이력 H02(nolock) on A.사원코드 = H02.사원코드 and H02.협회구분 = 'H02'  -- 손보
	left outer join 사원_생손보협회등록말소이력 H03(nolock) on A.사원코드 = H03.사원코드 and H03.협회구분 = 'H03'  -- 생보_제3보험
	left outer join 사원_생손보협회등록말소이력 H04(nolock) on A.사원코드 = H04.사원코드 and H04.협회구분 = 'H04'  -- 손보_제3보험 

	left outer join 사원마스터V_상세 SY (nolock) on A.사원코드 = SY.사원코드
	left outer join 사원_해촉자관리 HG (NOLOCK) on A.사원코드 = HG.사원코드
	left outer join 사원마스터V HG1 (NOLOCK) on HG.생보수금사원코드 = HG1.사원코드
	left outer join 사원마스터V HG2 (NOLOCK) on HG.손보수금사원코드 = HG2.사원코드
	left outer join 사원마스터V MO (NOLOCK) on MO.사원코드 = A.수정사원코드

	
	left outer join 사원_보수교육이력 HH01(NOLOCK) ON A.사원코드 = HH01.사원코드 and HH01.보수교육구분 ='H01'
	                                                                 and HH01.보수교육시작일 = ( select max(보수교육시작일) from 사원_보수교육이력 
	                                                                                              where 사원코드 = HH01.사원코드 
							                                                                        and 보수교육구분 = HH01.보수교육구분 )
	left outer join 사원_보수교육이력 HH02(NOLOCK) ON A.사원코드 = HH02.사원코드 and HH02.보수교육구분 ='H02'
	                                                                 and HH02.보수교육시작일 = ( select max(보수교육시작일) from 사원_보수교육이력 
	                                                                                              where 사원코드 = HH02.사원코드 
							                                                                        and 보수교육구분 = HH02.보수교육구분 )
	left outer join 사원_보수교육이력 HH03(NOLOCK) ON A.사원코드 = HH03.사원코드 and HH03.보수교육구분 ='H03'
	                                                                 and HH03.보수교육시작일 = ( select max(보수교육시작일) from 사원_보수교육이력 
	                                                                                              where 사원코드 = HH03.사원코드 
							                                                                        and 보수교육구분 = HH03.보수교육구분 )
	left outer join 사원_보수교육이력 HH04(NOLOCK) ON A.사원코드 = HH04.사원코드 and HH04.보수교육구분 ='H04'
	                                                                 and HH04.보수교육시작일 = ( select max(보수교육시작일) from 사원_보수교육이력 
	                                                                                              where 사원코드 = HH04.사원코드 
							                                                                        and 보수교육구분 = HH04.보수교육구분 )

	WHERE	A.사원코드 = @사원코드
END 
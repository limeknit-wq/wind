
CREATE PROC [dbo].[P_SawonListALL_사원리스트]
/*========================================================*/
-- 작성일	:	2017.06.16
-- 작성자	:	IC,Kim
-- 설명		:	사원 전체 리스트
-- 변경이력	:	2016.09.22 지사용 추가 : 계좌정보 제거

-- EXEC P_SawonListALL_사원엑셀출력용 'ALL','0000000001',''
-- select * from 사원마스터 where 점포코드 = '0000000286'
--select * from [dbo].[F_ORG_TopDown_현시점]('0000000987')
 

/*========================================================*/
 @GB				AS  NVARCHAR(4)
,@점포코드			AS	NVARCHAR(10)
,@성명              as nvarchar(30)
,@사번              as nvarchar(15)
,@직책코드          as nvarchar(10)
,@권한코드          as nvarchar(10)
,@퇴직자체크        as  nvarchar(4)
		
AS
SET ANSI_WARNINGS OFF
 
 

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

    -- 퇴직자처리 추가.
    if isnull(@퇴직자체크,'') ='' set @퇴직자체크 ='F'

	DECLARE @YYYY1      AS  NVARCHAR(4)
    ,       @YYYY2      AS  NVARCHAR(4)

	--음력으로 현재년도 조회
	SET @YYYY1 = LEFT(REPLACE(dbo.UFN_GET_LunarToSolar(SUBSTRING(CONVERT(NVARCHAR(8), GETDATE(), 112),1,4),1),'.','-'), 4);
	SET @YYYY2 = LEFT(REPLACE(SUBSTRING(CONVERT(NVARCHAR(8), GETDATE(), 112),1,4),'.','-'), 4);

	BEGIN

		IF @GB = 'ALL'
			BEGIN
				SELECT
					A.사원명,
					A.사원코드,
					REPLACE(DT.본부명,'본부', '')	AS 본부,
					DT.지사명							AS 지사,
					DT.지점명							AS 지점,
					DT.팀명								AS 팀,
					ISNULL(A.직책코드,'')				AS 직책코드,
					ISNULL(A.직무코드,'')				AS 직무코드,
					ISNULL(I.CD_AUTHORITY, '')			AS 권한코드,
					ISNULL(B.생보협회등록일자,'')		AS 생보협회등록일,
					ISNULL(B.생보협회말소일자,'')		AS 생보협회말소일,
					ISNULL(D.보수교육시작일자,'')		AS 생보보수교육시작,
					ISNULL(D.보수교육종료일자,'')		AS 생보보수교육종료,
					ISNULL(D.보수교육이수여부,'')		AS 생보보수교육이수,

					ISNULL(B.손보협회등록일자,'')			AS 손보협회등록일,
					ISNULL(B.손보협회말소일자,'')			AS 손보협회말소일,
					ISNULL(E.보수교육시작일자,'')		AS 손보보수교육시작,
					ISNULL(E.보수교육종료일자,'')		AS 손보보수교육종료,
					ISNULL(E.보수교육이수여부,'')		AS 손보보수교육이수,
					ISNULL(A.변액일자,'')				AS 변액자격취득일자,
					ISNULL(A.변액번호,'')				AS 변액자격번호,
					A.입사일자,
					A.퇴직일자,
					 ISNULL(F.휴대전화,F.휴대전화1+F.휴대전화2+F.휴대전화3) 	AS 휴대폰,
					A.이메일,
					A.현주소우편번호,
					A.현주소1							AS 현주소,
					A.현주소2							AS 현주소상세,
					SUBSTRING(A.주민번호, 0, 7)			AS 주민1,
					SUBSTRING(A.주민번호, 7, 14)		AS 주민2,
					F.생년월일,
					(CASE WHEN F.음양력구분_HU48 = 1 THEN '양력'
						  WHEN F.음양력구분_HU48 = 2 THEN '음력'
						  ELSE F.음양력구분_HU48
					END) 								AS 음양력구분_HU48,
					--''									AS 양력변환생년월일, --화면에서 처리
				    CASE WHEN ISDATE(F.생년월일) = 1
						THEN    CASE WHEN ISNULL(F.음양력구분_HU48, '1') = '1'
								THEN 
										REPLACE((@YYYY2 + '-' + SUBSTRING(F.생년월일,5,2) + '-' + SUBSTRING(F.생년월일,7,2)),'-','') 
								ELSE
										CASE WHEN LEFT(REPLACE(dbo.UFN_GET_LunarToSolar(@YYYY1+SUBSTRING(F.생년월일,5,4),0),'.',''), 4) <> @YYYY2
										THEN REPLACE(dbo.UFN_GET_LunarToSolar(@YYYY2+SUBSTRING(F.생년월일,5,4),0),'.','')
										ELSE REPLACE(dbo.UFN_GET_LunarToSolar(@YYYY1+SUBSTRING(F.생년월일,5,4),0),'.','')
										END 
								END
						ELSE    ''
						END
						    AS 양력변환생년월일,

					

					F.결혼기념일,
					F.사대보험가입여부,
					H.계좌번호,
					H.은행코드,
					H.예금주,
					CD.협회지점번호

				FROM 사원마스터v A (NOLOCK) 
					INNER JOIN F_ORG_TopDown(@점포코드) DT ON A.직상점포코드 = DT.점포코드
					
					LEFT OUTER JOIN 사원_상세2 B ON A.사원코드 = B.사원코드
			--		LEFT OUTER JOIN (
			--							SELECT 사원코드,
			--									협회구분,
			--									MAX(협회등록일자) AS 협회등록일자
			--							FROM 사원_생손보협회등록말소이력 (NOLOCK) 
			--							GROUP BY 사원코드, 협회구분 ) B ON A.사원코드 = B.사원코드 AND B.협회구분 = 'H01'
			--		LEFT OUTER JOIN (
			--							SELECT 사원코드,
			--									협회구분,
			--									MAX(협회등록일자) AS 협회등록일자
			--							FROM 사원_생손보협회등록말소이력 (NOLOCK) 
			--							GROUP BY 사원코드, 협회구분 ) C  ON A.사원코드 = C.사원코드 AND C.협회구분 = 'H02'
					LEFT OUTER JOIN (
										SELECT  사원코드,
												보수교육구분 AS 생손보구분,
												MAX(보수교육시작일) AS 보수교육시작일자,
												MAX(보수교육종료일) AS 보수교육종료일자,
												MAX(보수교육이수여부) AS 보수교육이수여부
										FROM 사원_보수교육이력  (NOLOCK)

										GROUP BY 사원코드, 보수교육구분 ) D ON A.사원코드 = D.사원코드 AND D.생손보구분 = 'ED0101'
					LEFT OUTER JOIN (
										SELECT  사원코드,
												보수교육구분 AS 생손보구분,
												MAX(보수교육시작일) AS 보수교육시작일자,
												MAX(보수교육종료일) AS 보수교육종료일자,
												MAX(보수교육이수여부) AS 보수교육이수여부
										FROM 사원_보수교육이력 (NOLOCK)
										GROUP BY 사원코드, 보수교육구분 ) E ON A.사원코드 = E.사원코드 AND E.생손보구분 = 'ED0102'
					LEFT OUTER JOIN 사원_상세1 F (NOLOCK) ON A.사원코드 = F.사원코드
					--LEFT OUTER JOIN (
					--					SELECT  사원코드,
					--							MAX(변액자격) AS 변액자격취득일자,
					--							MAX(변액자격번호) AS 변액자격번호
					--					FROM 사원_상세2 (NOLOCK)
					--					GROUP BY 사원코드 ) G ON A.사원코드 = G.사원코드
					LEFT OUTER JOIN 사원_계좌정보 H (NOLOCK) ON A.사원코드 = H.사원코드 AND H.계좌구분 = '01' AND H.종료일자 = '99991231'
					LEFT OUTER JOIN SY_SYSUSER I (NOLOCK) ON A.사원코드 = I.NO_EMP and I.YN_ONE ='T'
					LEFT OUTER JOIN 점포마스터	CD ON A.점포코드 = CD.점포코드
				WHERE A.퇴직여부 = @퇴직자체크
				AND DT.점포코드 IS NOT NULL
				ORDER BY 본부, 지사, 지점, 팀, A.사원명
			END

		IF @GB = 'JISA'		--계좌정보 제외
			BEGIN
				SELECT
					A.사원명,
					A.사원코드,
					REPLACE(DT.본부명,'본부', '')	AS 본부,
					DT.지사명							AS 지사,
					DT.지점명							AS 지점,
					DT.팀명								AS 팀,
					ISNULL(A.직책코드,'')				AS 직책코드,
					ISNULL(A.직무코드,'')				AS 직무코드,
					ISNULL(I.CD_AUTHORITY, '')			AS 권한코드,
					ISNULL(B.생보협회등록일자,'')		AS 생보협회등록일,
					ISNULL(B.생보협회말소일자,'')		AS 생보협회말소일,
					ISNULL(D.보수교육시작일자,'')		AS 생보보수교육시작,
					ISNULL(D.보수교육종료일자,'')		AS 생보보수교육종료,
					ISNULL(D.보수교육이수여부,'')		AS 생보보수교육이수,

					ISNULL(B.손보협회등록일자,'')		AS 손보협회등록일,
					ISNULL(B.손보협회말소일자,'')		AS 손보협회말소일,
					ISNULL(E.보수교육시작일자,'')		AS 손보보수교육시작,
					ISNULL(E.보수교육종료일자,'')		AS 손보보수교육종료,
					ISNULL(E.보수교육이수여부,'')		AS 손보보수교육이수,
					ISNULL(A.변액일자,'')				AS 변액자격취득일자,
					ISNULL(A.변액번호,'')				AS 변액자격번호,
					A.입사일자,
					A.퇴직일자,
					ISNULL(F.휴대전화,F.휴대전화1+F.휴대전화2+F.휴대전화3)	AS 휴대폰,
					A.이메일,
					A.현주소우편번호,
					A.현주소1							AS 현주소,
					A.현주소2							AS 현주소상세,
					SUBSTRING(A.주민번호, 0, 7)			AS 주민1,
					SUBSTRING(A.주민번호, 7, 14)		AS 주민2,
					F.생년월일,
					(CASE WHEN F.음양력구분_HU48 = 1 THEN '양력'
						  WHEN F.음양력구분_HU48 = 2 THEN '음력'
						  ELSE F.음양력구분_HU48
					END) 								AS 음양력구분_HU48,
					''									AS 양력변환생년월일, --화면에서 처리 
					F.결혼기념일,
					F.사대보험가입여부,
					CD.협회지점번호
				FROM 사원마스터v A (NOLOCK) 
					INNER JOIN F_ORG_TopDown_현시점(@점포코드) DT ON A.직상점포코드 = DT.점포코드
	--				LEFT OUTER JOIN (
	--									SELECT 사원코드, 
	--											협회구분,
	--											MAX(협회등록일자) AS 협회등록일자
	--									FROM 사원_생손보협회등록말소이력 (NOLOCK) 
	--									GROUP BY 사원코드, 협회구분 ) B ON A.사원코드 = B.사원코드 AND B.협회구분 = 'H01'
	--				LEFT OUTER JOIN (
	--									SELECT 사원코드,
	--											협회구분,
	--											MAX(협회등록일자) AS 협회등록일자
	--									FROM 사원_생손보협회등록말소이력 (NOLOCK) 
	--									GROUP BY 사원코드, 협회구분 ) C  ON A.사원코드 = C.사원코드 AND C.협회구분 = 'H02'

					LEFT OUTER JOIN 사원_상세2 B ON A.사원코드 = B.사원코드
				--	LEFT OUTER JOIN (
				--						SELECT  사원코드,
				--								생손보구분,
				--								MAX(보수교육시작일자) AS 보수교육시작일자,
				--								MAX(보수교육종료일자) AS 보수교육종료일자,
				--								MAX(보수교육이수여부) AS 보수교육이수여부
				--						FROM 사원_보수교육이력 (NOLOCK)
				--						GROUP BY 사원코드, 생손보구분 ) D ON A.사원코드 = D.사원코드 AND D.생손보구분 = 'ED0101'
				--	LEFT OUTER JOIN (
				--						SELECT  사원코드,
				--								생손보구분,
				--								MAX(보수교육시작일자) AS 보수교육시작일자,
				--								MAX(보수교육종료일자) AS 보수교육종료일자,
				--								MAX(보수교육이수여부) AS 보수교육이수여부
				--						FROM 사원_보수교육이력 (NOLOCK)
				--						GROUP BY 사원코드, 생손보구분 ) E ON A.사원코드 = E.사원코드 AND E.생손보구분 = 'ED0102'

					LEFT OUTER JOIN (
										SELECT  사원코드,
												보수교육구분,
												MAX(보수교육시작일) AS 보수교육시작일자,
												MAX(보수교육종료일) AS 보수교육종료일자,
												MAX(보수교육이수여부) AS 보수교육이수여부
										FROM 사원_보수교육이력 (NOLOCK)
										GROUP BY 사원코드, 보수교육구분 ) D ON A.사원코드 = D.사원코드 AND D.보수교육구분 = 'ED0101'
					LEFT OUTER JOIN (
										SELECT  사원코드,
												보수교육구분,
												MAX(보수교육시작일) AS 보수교육시작일자,
												MAX(보수교육종료일) AS 보수교육종료일자,
												MAX(보수교육이수여부) AS 보수교육이수여부
										FROM 사원_보수교육이력 (NOLOCK)
										GROUP BY 사원코드, 보수교육구분 ) E ON A.사원코드 = E.사원코드 AND E.보수교육구분 = 'ED0102'
					LEFT OUTER JOIN 사원_상세1 F (NOLOCK) ON A.사원코드 = F.사원코드
			--		LEFT OUTER JOIN (
			--							SELECT  사원코드,
			--									MAX(변액자격취득일자) AS 변액자격취득일자,
			--									MAX(변액자격번호) AS 변액자격번호
			--							FROM 사원_상세2 (NOLOCK)
			--							GROUP BY 사원코드 ) G ON A.사원코드 = G.사원코드
					LEFT OUTER JOIN SY_SYSUSER I (NOLOCK) ON A.사원코드 = I.NO_EMP and I.YN_ONE ='T'
					LEFT OUTER JOIN 점포마스터	CD ON A.점포코드 = CD.점포코드
				WHERE A.퇴직여부 = @퇴직자체크
				AND DT.점포코드 IS NOT NULL
				ORDER BY 본부, 지사, 지점, 팀, A.사원명
			END

	END

END


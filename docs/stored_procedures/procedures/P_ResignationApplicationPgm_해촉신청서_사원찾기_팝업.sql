-- =============================================
-- Author:      김정기
-- Create date: 2019.06.24
-- Description: 해촉신청서 사원찾기 팝업

-- exec P_ResignationApplicationPgm_해촉신청서_사원찾기_팝업 '0000000000','M000008','','','F'
-- exec P_ResignationApplicationPgm_해촉신청서_사원찾기_팝업 '0000000000','M240331','','','F'
-- exec P_ResignationApplicationPgm_해촉신청서_사원찾기_팝업 N'0000000000','M211420',NULL,NULL,N'F',N'',NULL

	-- select TOP 1 변액자격,* from 사원마스터V 
	-- select 사대보험가입여부,사대보험가입일자,* from 사원_상세1

	
	--	select *
	--	from 사원_상세1
	--	where ISNULL(사대보험가입여부,'') <> ''
	--	
	--	
--		selecT  생보사,생보사자격,* from 사원마스터 where 사원코드 = 'M000008'
--		selecT  생보사,생보사자격,* from 사원마스터V where 사원코드 = 'M000008'
--		selecT  생보사,생보사자격,* from 사원마스터V_상세 where 사원코드 = 'M000008'
--		selecT * from 사원_상세1 where 사원코드 = 'M000008'
--		selecT * from 사원_상세2 where 사원코드 = 'M000008'
-- =============================================
CREATE PROCEDURE [dbo].[P_ResignationApplicationPgm_해촉신청서_사원찾기_팝업]
	@점포코드		VARCHAR(10)	= ''
	,@사원코드		VARCHAR(10)	= ''
	,@사원명		VARCHAR(50)	= ''
	,@권한코드		VARCHAR(10)	= ''
	,@퇴직여부		VARCHAR(1)	= ''
	,@주민등록번호	VARCHAR(13)	= ''
	,@휴대폰		VARCHAR(11)	= ''
AS
BEGIN

    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

--	set @퇴직여부 = case when @퇴직여부 = 'F' then '0' else '1' end
	set @주민등록번호 = REPLACE(@주민등록번호,'-','')
	set @휴대폰 = REPLACE(@휴대폰,'-','')

	-- 1. 사원정보 추출
		select	b.사원코드, b.사원명, b.직책코드, b.직책, b.재직구분명 as 재직여부,b.퇴직여부, b.퇴직일자, b.소속조직명, b.점포코드, b.점포명
				, b.사업단, b.사업단명, b.본부, b.본부명, b.지점, b.지점명, b.센터, b.센터명, b.팀, b.팀명
				, b.이메일, case when isnull(b.휴대폰,'') = '' then c.휴대전화1+c.휴대전화2+c.휴대전화3 else b.휴대폰 end AS 휴대전화
		        , b.주민번호, b.현주소1+' '+현주소2 AS 주소, b.입사일자, b.위촉일자, b.위촉차월수
				, b.직상점포코드
				, b.사업단장사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = B.사업단장사번) AS 사업단장명
				, b.본부장사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = B.본부장사번) AS 본부장명
				, b.지점장사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = B.지점장사번) AS 지점장명
				, b.팀장사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = B.팀장사번) AS 팀장성명
				, b.현주소우편번호, b.현주소1, b.현주소2, b.해촉일자
				, b.권한코드, b.권한명
		        --, hu2.위촉예정일
				, B.사원구분
				, B.조직권한코드
				, ISNULL(F.변경일자,'') AS 점포및직책변경일자
				, case when isnull(b.소속지점협회코드,'') = '' then G.협회지점번호 else b.소속지점협회코드 end AS 현재_소속협회코드
				, case when isnull(b.소속지점협회코드,'') = '' then G.협회신고명 else ( select top 1 협회신고명  from 점포마스터 where 협회지점번호 = b.소속지점협회코드 and 사용여부 ='T') end AS 현재_소속협회명
				, ISNULL(B.변액자격,'N') AS 변액자격
				, CASE	WHEN ISNULL(C.사대보험가입여부, '') = ''
						THEN 'F'
						ELSE C.사대보험가입여부
						END	AS 사대보험가입여부
				, C.사대보험가입일자 AS 사대보험가입일자
				, ISNULL(b.협회등록상태,'N') AS 협회등록여부
				, D.생보협회보험사
				, D.생보협회경력여부
				, D.생보자격구분
				, D.생보협회등록일자
				, D.생보협회말소일자

				, D.손보협회보험사
				, D.손보협회경력여부
				, D.손보자격구분
				, D.손보협회등록일자
				, D.손보협회말소일자
				, b.외국인여부
		from	사원마스터V	b  with(nolock)
				inner join F_ORG_TopDown(@점포코드) a on a.점포코드 =  b.직상점포코드
				left outer join 사원_상세1	c with(nolock) on b.사원코드 = c.사원코드  
				left outer join 사원_상세2	d with(nolock) on b.사원코드 = d.사원코드  
				LEFT OUTER JOIN	( SELECT 사원코드, MAX(변경일자) AS 변경일자
								  FROM 사원점포변경이력 with(nolock)
								  WHERE	종료년월 = '999912' 
								  --AND	직책코드 IN ('00025', '00027')
								  GROUP BY 사원코드
								  ) F ON B.사원코드 = F.사원코드
				
		
				 LEFT OUTER JOIN 점포마스터 G ON a.지점 = G.점포코드
		WHERE	A.회사코드 IS NOT NULL
		--AND		CASE WHEN @사원코드 = '' THEN '1' ELSE B.사원코드		 END
		--=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드		 END
		--AND		CASE WHEN @사원명 = '' THEN '1' ELSE B.사원명			 END
		--=		CASE WHEN @사원명 = '' THEN '1' ELSE @사원명			 END
		--AND		CASE WHEN @권한코드 = '' THEN '1' ELSE B.권한코드		 END
		--=		CASE WHEN @권한코드 = '' THEN '1' ELSE @권한코드		 END
		--AND		CASE WHEN @퇴직여부 = '' THEN '1' ELSE B.퇴직여부		 END
		--=		CASE WHEN @퇴직여부 = '' THEN '1' ELSE @퇴직여부		 END
		--AND		CASE WHEN @주민등록번호 = '' THEN '1' ELSE B.주민번호	 END
		--=		CASE WHEN @주민등록번호 = '' THEN '1' ELSE @주민등록번호 END
		--AND		CASE WHEN @휴대폰 = '' THEN '1' ELSE B.휴대폰			 END
		--=		CASE WHEN @휴대폰 = '' THEN '1' ELSE @휴대폰			 END

		AND		ISNULL(B.사원코드 ,'')	LIKE ISNULL(@사원코드,'')+'%'
		AND		ISNULL(B.사원명	  ,'')	LIKE ISNULL(@사원명,'')+'%'
		AND		ISNULL(B.권한코드 ,'')	LIKE ISNULL(@권한코드,'')+'%'
		AND		ISNULL(B.퇴직여부 ,'')	LIKE ISNULL(@퇴직여부,'')+'%'
		AND		ISNULL(B.주민번호 ,'')	LIKE ISNULL(@주민등록번호,'')+'%'
		AND		ISNULL(B.휴대폰 ,'')	LIKE ISNULL(@휴대폰,'')+'%'
		
		ORDER BY 사원코드

		
	
		--UPDATE	A
		--SET		생보수금계약여부	= CASE WHEN ISNULL(B.계약건수,0) = 0 THEN 'N' ELSE 'Y' END 
		--		,손보수금계약여부	= CASE WHEN ISNULL(C.계약건수,0) = 0 THEN 'N' ELSE 'Y' END 
		--FROM	#TMP_사원정보 AS A
		--LEFT OUTER JOIN (
		--					SELECT top 1수금_사원코드
		--							,보험사코드
		--							,증권번호
		--							,COUNT(*) AS 계약건수
		--					FROM #TMP_사원정보 AS AA
		--					LEFT OUTER JOIN
		--							계약마스터_보유계약V AS BB (NOLOCK)
		--					ON		AA.사원코드 = BB.수금_사원코드 
		--					AND		LEFT(보험사코드,4) = 'ISR1'
		--					AND		BB.계약상태 IN ('C01','C07','C06') -- 정상, 실효, 만기
		--					AND		BB.모집자구분 = '1' --대표인것만...
		--					GROUP BY 수금_사원코드,보험사코드,증권번호
		--				) AS B ON A.사원코드 = B.수금_사원코드
		--LEFT OUTER JOIN (
		--					SELECT top 1 수금_사원코드
		--							,보험사코드
		--							,증권번호
		--							,COUNT(*) AS 계약건수
		--					FROM #TMP_사원정보 AS AA
		--					LEFT OUTER JOIN
		--							계약마스터_보유계약V AS BB (NOLOCK)
		--					ON		AA.사원코드 = BB.수금_사원코드 
		--					AND		LEFT(보험사코드,4) = 'ISR1'
		--					AND		BB.계약상태 IN ('C01','C07','C06') -- 정상, 실효, 만기
		--					AND		BB.모집자구분 = '1' --대표인것만...
		--					GROUP BY 수금_사원코드,보험사코드,증권번호
		--				) AS C ON A.사원코드 = B.수금_사원코드


		---- 3. 결과
		--SELECT	A.사원코드, A.사원명, A.직책코드, A.직책, A.재직여부, A.퇴직여부, A.퇴직일자, A.소속조직명, A.점포코드, A.점포명
		--		, A.본부, A.본부명, A.지사, A.지사명, A.지점, A.지점명, A.팀, A.팀명
		--		, A.이메일, A.휴대전화
		--        , A.주민번호, A.주소, A.입사일자, A.위촉일자, A.위촉차월수
		--		, A.최초협회등록일, A.협회말소일자
		--		, A.직상점포코드
		--	--	, A.MP사번, A.MP성명
		--	--	, A.MENTOR사번, A.MENTOR성명
		--		, A.현주소우편번호, A.현주소1, A.현주소2, A.해촉일자
		--		, A.권한코드, A.권한명
		--	--	, A.RM사번, A.RM성명
		--        , A.위촉예정일
		--		, A.사원구분
		--		, A.조직권한코드
		--	--	, A.점포및직책변경일자
		--	--	, A.본인이하_사원수
		--		, A.채널, A.채널명, A.변액자격
		--		, A.사대보험가입여부, A.사대보험가입일자
		--		--, A.생보수금계약여부
		--		--, A.손보수금계약여부
		--FROM	#TMP_사원정보 AS A
		
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END







-- 신전산 MegaNet 반영 완료

CREATE view [dbo].[조직변경이력_수수료V]
as

	SELECT	X.사원코드,Y.사원명
	        ,Y.해촉일자
			
			,X.채널              AS 본부코드   --채널 -> 본부코드
			,ISNULL(D.점포명,'') AS 본부명

			,X.본부              AS 지사코드   --본부 -> 지사코드
			,ISNULL(E.점포명,'') AS 지사명

			,X.지사              AS 지점코드   --지사 -> 지점코드
			,ISNULL(G.점포명,'') AS 지점명

			,x.지점				as 센터코드			-- 지점 -> 센터
			,ISNULL(H.점포명,'') as 센터명

			,X.팀                AS 팀코드   
			,ISNULL(F.점포명,'') AS 팀명

			,X.시작년월
			,X.종료년월
		    ,'' AS 비고
			,X.등록일자
			,ISNULL((SELECT	TOP 1 직급명
					   FROM	직급변경이력V AS A (NOLOCK)
					  WHERE	X.종료년월 BETWEEN A.시작일자 AND A.종료일자
					    AND	A.사원코드 = X.사원코드
					  ORDER BY 시스템일자 DESC),'FC') AS 직급명
		     
	FROM	사원점포변경이력 AS X (NOLOCK)
			INNER JOIN 사원마스터V AS Y (NOLOCK) ON X.사원코드 = Y.사원코드
			LEFT OUTER JOIN 점포마스터 AS D (NOLOCK) ON ISNULL(X.채널,'') <> ''   AND X.채널   = D.점포코드 

	        LEFT OUTER JOIN 점포마스터 AS E (NOLOCK) ON ISNULL(X.본부,'') <> ''   AND X.본부   = E.점포코드 
	        	        	        
			LEFT OUTER JOIN 점포마스터 AS G (NOLOCK) ON ISNULL(X.지사,'') <> ''   AND X.지사   = G.점포코드 
	        LEFT OUTER JOIN 점포마스터 AS H (NOLOCK) ON ISNULL(X.지점,'') <> ''     AND X.지점     = H.점포코드 
			LEFT OUTER JOIN 점포마스터 AS F (NOLOCK) ON ISNULL(X.팀,'') <> ''     AND X.팀     = F.점포코드 
	WHERE	X.채널 IN ('0000000008','0000000767','0000000016')
	AND		Y.재직구분명 NOT IN ('해촉','퇴직')


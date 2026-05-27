

-- 신전산 MegaNet 반영 완료

-- P_수수료상세검색_백업_20200616 '20150930','20151029','0000003','00000','00000','00000','M210001','',''

CREATE procedure [dbo].[P_수수료상세검색_백업_20200616]
	@시작일자	varchar(10) = '',
	@종료일자	varchar(10) = '',
	@본부명		varchar(50) = '',
	@지사명		varchar(50) = '',
	@지점명		varchar(50) = '',
	@센터명		varchar(50) = '',
	@팀명		varchar(50) = '',
	@사원코드  	varchar(10) = '',
	@수수료명   varchar(10) = '',	
	@증권번호   varchar(50) = ''
as

set nocount on

if isnull(@본부명,'')	in ('','전체','00000','0000000000') select @본부명 = '';
if isnull(@지사명,'')	in ('','전체','00000','0000000000') select @지사명 = '';
if isnull(@지점명,'')	in ('','전체','00000','0000000000') select @지점명 = '';
if isnull(@센터명,'')	in ('','전체','00000','0000000000') select @센터명 = '';
if isnull(@팀명,'')	    in ('','전체','00000','0000000000') select @팀명   = '';
if isnull(@수수료명,'') in ('','전체')  select @수수료명 = '';

IF isnull(@증권번호,'') in ('','null') select @증권번호 = '';

--프로그램상에서 년월까지만 선택해서 전달됨으로 시작/종료일자 조정작업
-----------------------------------------------------------------------//시작
IF @시작일자 IN ('','null') SELECT @시작일자 = CONVERT(VARCHAR(8),GETDATE(),112);
IF @종료일자 IN ('','null') SELECT @종료일자 = CONVERT(VARCHAR(8),GETDATE(),112);

SELECT @시작일자 = LEFT(@시작일자,6)+'01';  --시작일자

IF LEFT(@종료일자,6) < '999912'
   SELECT @종료일자 = CONVERT(VARCHAR(8),DATEADD(DD, -1,DATEADD(MM, 1, LEFT(@종료일자,6)+'01')),112);  --말일자
-----------------------------------------------------------------------//끝

if @본부명 = '0000000003' begin	--0000003	메가리치

    /****************************************************************************
	              계약정보에서 수수료직급 조회(시작)
	 ****************************************************************************/
	create table #수수료계약(
	  적용월      varchar(6), 
	  보험사      varchar(50),
	  증권번호    varchar(50),
	  수수료직급  varchar(20)
	)

	--수수료지급 임시저장
	insert #수수료계약(적용월, 보험사, 증권번호, 수수료직급)
    select 적용월, 보험사, 증권번호, max(수수료직급) 수수료직급         
      from 수수료계약업로드 (nolock)
     WHERE 적용월 BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
	   AND 증권번호 LIKE '%'+@증권번호+'%'
     GROUP BY 적용월, 보험사, 증권번호
		
    -- 증권번호 앞 0 제거 ----------------------------------------------
    while 1=1 
    begin
    	  update #수수료계약 set 증권번호 = substring(증권번호,2,50) where 증권번호 like '0%'
    	  if @@ROWCOUNT = 0 break
    end
    ---------------------------------------------------------------------
	 
    /****************************************************************************
	              계약정보에서 수수료직급 조회(끝)
	 ****************************************************************************/

   SELECT CONVERT(VARCHAR(8), DATEADD(DAY,-1,DATEADD(MM,1,업적년월+'01')),112) AS 업적일자, 
          LEFT(CONVERT(VARCHAR(10),DATEADD(MONTH,1,업적년월+'01'),112),6) AS 지급일자,
          사원코드, 사원명, 본부코드, 본부명, 지사코드,지사명,지점코드,지점명,센터코드,센터명,팀코드,팀명,
          제휴사명 AS 보험사명, 
          수수료명,증권번호, 상품명,회차,수수료구분,지급구분, 납입보험료, 환산보험료,지급액,기지급일, 상품종류, 마감구분, 등록자, 비고,
          ISNULL(계약일자,'') AS 계약일자,		  
		  ISNULL(계약자,'') AS 계약자,
		  (SELECT 수수료직급 
		     FROM #수수료계약 B  
		    WHERE B.적용월 = LEFT(A.업적년월,6) AND B.증권번호 = A.증권번호 AND B.보험사 = A.제휴사) AS 수수료직급,
          '' AS 비고2  --마지막 칼럼용(화면에서 칼럼수 체크할때 사용하기 위함)
     FROM 수수료상세_사원V A (NOLOCK)
    WHERE 업적년월 BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
      AND 본부코드 = @본부명
	  AND 수수료구분 <> '관리자' -- 2020.06.05 손혜진 추가 : 센터장한테 지급상세내역 오픈됨, 상위 조직의 관리자 수수료 보이는 문제로 주석처리
      AND 지사코드 LIKE @지사명+'%'
      AND 지점코드 LIKE @지점명+'%'
      AND 센터코드 LIKE @센터명+'%'
	  AND 팀코드   LIKE @팀명+'%'
      
      AND 사원코드 NOT IN ('ADMIN','ADM1N','000000')
      AND (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
	    = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
	  AND (CASE WHEN @수수료명 = '' THEN '1' ELSE A.수수료명 END)
	    = (CASE WHEN @수수료명 = '' THEN '1' ELSE @수수료명  END)
      AND (CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
	    = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호  END)

    --2.관리자(※2020.06.05 백성흠 추가)
   UNION ALL
   SELECT CONVERT(VARCHAR(8), DATEADD(DAY,-1,DATEADD(MM,1,A.업적년월+'01')),112) AS 업적일자, 
          LEFT(CONVERT(VARCHAR(10),DATEADD(MONTH,1,A.업적년월+'01'),112),6) AS 지급일자,
          A.사원코드, A.사원명, A.본부코드, A.본부명, A.지사코드,A.지사명,A.지점코드,A.지점명,A.센터코드,A.센터명,A.팀코드,A.팀명,
          A.제휴사명 AS 보험사명, 
          A.수수료명,A.증권번호,A.상품명,A.회차,A.수수료구분,A.지급구분, A.납입보험료, A.환산보험료,A.지급액,A.기지급일, A.상품종류, A.마감구분, A.등록자, A.비고,
          ISNULL(A.계약일자,'') AS 계약일자,		  
		  ISNULL(A.계약자,'') AS 계약자,
		  '' AS 수수료직급,
          '' AS 비고2  --마지막 칼럼용(화면에서 칼럼수 체크할때 사용하기 위함)
     FROM 수수료상세_사원V A (NOLOCK)
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                   AND A.업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6)
		                                   AND A.본부코드 = B.채널
                                           AND A.지사코드 = ISNULL(B.본부,'')
                                           AND A.지점코드 = ISNULL(B.지사,'')
                                           AND A.센터코드 = ISNULL(B.지점,'')
                                           AND A.팀코드   = ISNULL(B.팀,'')
    WHERE A.업적년월 BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
      AND (CASE WHEN @본부명 = '' THEN '1' ELSE A.본부코드 END)
	    = (CASE WHEN @본부명 = '' THEN '1' ELSE @본부명    END)
	  AND A.수수료구분 = '관리자'
      AND A.지사코드 LIKE @지사명+'%'
      AND A.지점코드 LIKE @지점명+'%'
      AND A.센터코드 LIKE @센터명+'%'
      AND A.팀코드   LIKE @팀명+'%'
      AND A.사원코드 NOT IN ('ADMIN','ADM1N','000000')
      AND (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
	    = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
	  AND (CASE WHEN @수수료명 = '' THEN '1' ELSE A.수수료명 END)
	    = (CASE WHEN @수수료명 = '' THEN '1' ELSE @수수료명  END)
      AND (CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
	    = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호  END)
    ORDER BY 업적일자,수수료구분
END
ELSE BEGIN
   --1.본인자료
   SELECT CONVERT(VARCHAR(8), DATEADD(DAY,-1,DATEADD(MM,1,업적년월+'01')),112) AS 업적일자, 
          LEFT(CONVERT(VARCHAR(10),DATEADD(MONTH,1,업적년월+'01'),112),6) AS 지급일자,
          사원코드, 사원명, 본부코드, 본부명, 지사코드,지사명,지점코드,지점명,센터코드,센터명,팀코드,팀명,
          제휴사명 AS 보험사명, 
          수수료명,증권번호,상품명,회차,수수료구분,지급구분, 납입보험료, 환산보험료,지급액,기지급일, 상품종류, 마감구분, 등록자, 비고,
          ISNULL(계약일자,'') AS 계약일자,		  
		  ISNULL(계약자,'') AS 계약자,
		  '' AS 수수료직급,
          '' AS 비고2  --마지막 칼럼용(화면에서 칼럼수 체크할때 사용하기 위함)
     FROM 수수료상세_사원V A (NOLOCK)
    WHERE 업적년월 BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
	  
      AND (CASE WHEN @본부명 = '' THEN '1' ELSE A.본부코드 END)
	    = (CASE WHEN @본부명 = '' THEN '1' ELSE @본부명    END)
	  AND 수수료구분 <> '관리자' -- 2020.06.05 손혜진 추가 : 센터장한테 지급상세내역 오픈됨, 상위 조직의 관리자 수수료 보이는 문제로 주석처리
      AND 지사코드 LIKE @지사명+'%'
      AND 지점코드 LIKE @지점명+'%'
      AND 센터코드 LIKE @센터명+'%'
      AND 팀코드   LIKE @팀명+'%'
      AND 사원코드 NOT IN ('ADMIN','ADM1N','000000')
      AND (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
	    = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)			        
	  AND (CASE WHEN @수수료명 = '' THEN '1' ELSE A.수수료명 END)
	    = (CASE WHEN @수수료명 = '' THEN '1' ELSE @수수료명  END)
      AND (CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
	    = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호  END)
  
    --2.관리자(※2020.06.05 백성흠 추가)
   UNION ALL
   SELECT CONVERT(VARCHAR(8), DATEADD(DAY,-1,DATEADD(MM,1,A.업적년월+'01')),112) AS 업적일자, 
          LEFT(CONVERT(VARCHAR(10),DATEADD(MONTH,1,A.업적년월+'01'),112),6) AS 지급일자,
          A.사원코드, A.사원명, A.본부코드, A.본부명, A.지사코드,A.지사명,A.지점코드,A.지점명,A.센터코드,A.센터명,A.팀코드,A.팀명,
          A.제휴사명 AS 보험사명, 
          A.수수료명,A.증권번호,A.상품명,A.회차,A.수수료구분,A.지급구분, A.납입보험료, A.환산보험료,A.지급액,A.기지급일, A.상품종류, A.마감구분, A.등록자, A.비고,
          ISNULL(A.계약일자,'') AS 계약일자,		  
		  ISNULL(A.계약자,'') AS 계약자,
		  '' AS 수수료직급,
          '' AS 비고2  --마지막 칼럼용(화면에서 칼럼수 체크할때 사용하기 위함)
     FROM 수수료상세_사원V A (NOLOCK)
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                   AND A.업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6)
		                                   AND A.본부코드 = B.채널
                                           AND A.지사코드 = ISNULL(B.본부,'')
                                           AND A.지점코드 = ISNULL(B.지사,'')
                                           AND A.센터코드 = ISNULL(B.지점,'')
                                           AND A.팀코드   = ISNULL(B.팀,'')
    WHERE A.업적년월 BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
      AND (CASE WHEN @본부명 = '' THEN '1' ELSE A.본부코드 END)
	    = (CASE WHEN @본부명 = '' THEN '1' ELSE @본부명    END)
	  AND A.수수료구분 = '관리자'
      AND A.지사코드 LIKE @지사명+'%'
      AND A.지점코드 LIKE @지점명+'%'
      AND A.센터코드 LIKE @센터명+'%'
      AND A.팀코드   LIKE @팀명+'%'
      AND A.사원코드 NOT IN ('ADMIN','ADM1N','000000')
      AND (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
	    = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
	  AND (CASE WHEN @수수료명 = '' THEN '1' ELSE A.수수료명 END)
	    = (CASE WHEN @수수료명 = '' THEN '1' ELSE @수수료명  END)
      AND (CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
	    = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호  END)
    ORDER BY 업적일자,수수료구분
END

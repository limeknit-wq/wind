 

CREATE PROC [dbo].[P_SocietyRegistedBranchList_점포현황]
/*========================================================*/
-- 작성일   :   2016.05.17
-- 작성자   :   
-- 설명     :   점포현황 조회
-- 변경이력 :
-- EXEC [P_점포현황] '', '', '', '서울'
/*========================================================*/
 @점포코드          AS  NVARCHAR(10)
,@지사구분          AS  NVARCHAR(10)    -- 전체, 지사, 지점레벨
,@주소              AS  NVARCHAR(100)
,@지역				AS  NVARCHAR(3)
,@기준년월          AS  NVARCHAR(6)
,@점포명			AS	NVARCHAR(50)
AS


-- P_SocietyRegistedBranchList_점포현황 '0000000000','','','','',''

 

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
-- 대칭키 오픈 후 암호화 저장방법 및 복호화 방법
--OPEN SYMMETRIC KEY SSN_Key
--DECRYPTION BY CERTIFICATE JuminNum;

  declare @점포레벨 varchar(1)

  set @지사구분 = isnull(@지사구분,'')
  
  --select @점포레벨 = case @지사구분 when '지사' then '6'  -- 지점레벨 안보이게.. 
   --                                 when '지점' then '5'  -- 
  
    --
  IF ISNULL(@점포코드,'')='' SET @점포코드 ='0000000000'

    SELECT  --CASE WHEN B.NM_CODE = '본부'
            --THEN '본사' ELSE B.NM_CODE END								AS 지역
       A.사업단 
	 , A.사업단명  
    ,       A.본부
    ,       A.본부명
    --,       A.지사  
    --,       A.지사명  
	,       A.지점 
	,       A.지점명
	,       A.지점명 as 점포명
	,       A.지점 as 점포코드
	,       hr.NM_CODE as 지역
    ,       A.협회등록지점장명
    ,       A.휴대폰
    ,       A.전화번호
    ,       A.팩스번호

    ,       A.우편번호
    ,       A.주소

    ,       A.협회신고일
	,       A.협회신고명
    ,       A.협회지점번호
    ,       A.사용인감번호

    --,       HU.생보유자격여부											AS 생보유자격여부
    --,       HU.손보유자격여부											AS 손보유자격여부

	,       A.MP명 지점장
	--,       MP.휴대폰1+'-'+MP.휴대폰2+'-'+MP.휴대폰3 as MP연락처
	,       A.OM명 
	--,       o.직급명_new as 직책명
    /*,       CASE WHEN ISNULL(G.임차여부, 'F') = 'T'
            THEN ISNULL(H.NM_CODE, '')
            ELSE ''
            END															AS 임차여부
			*/  
    FROM    점포마스터V					A 
			--left outer join 사원마스터v MP(nolock) on a.MP = MP.사원코드 
			--left outer join 사원마스터v o(nolock) on a.OM = o.사원코드 
			left outer join SY_HRCODE hr(nolock) on a.지역코드 = hr.CD_CODE and hr.CL_CODE = 'IS20'
          
             INNER JOIN F_ORG_TopDown(@점포코드) FA ON A.점포코드 = FA.점포코드 and FA.레벨 < 6
    WHERE   1 = 1
    --AND       A.YN_USE = 'T'
    AND     A.사용여부 = 'T'
	--and     A.사업단 not in ('0000000180','0000000001') 
	and     A.점포코드 not in ('0000000000')

	--and     A.점포영업유무 ='T'
  --and     A.점포레벨 <   6 
	/*    and 
	  ( case when @지사구분='' then A.점포레벨 else 1 end 
	      = case when @지사구분='' then 2 else 1 end 
     or case when @지사구분='' then A.점포레벨 else '1' end 
	      = case when @지사구분='' then '4' else '1' end 
     or case when @지사구분='' then A.점포레벨 else '1' end 
	      = case when @지사구분='' then '5' else '1' end	
	 or case when @지사구분='' then A.점포레벨 else '1' end 
	      = case when @지사구분='' then 0 else '1' end		  	   
     )
     and case when @지사구분='지사' then A.점포레벨 else '1' end 
	      = case when @지사구분='지사' then '4' else '1' end 
     and ( case when @지사구분='지점' then A.점포레벨 else '1' end 
	      = case when @지사구분='지점' then '5' else '1' end 
          or case when @지사구분='지점' then A.점포레벨 else '1' end 
	      = case when @지사구분='지점' then '0' else '1' end 
		  )
       */

	--and  A.점포레벨 not in (@점포레벨)

    --협회등록된
    --AND     ISDATE(A.협회신고일) = 1
	--and     left(isnull(A.협회신고일,''),6) <= @기준년월 
   -- AND     (ISNULL(A.협회폐쇄일, '') = '' or A.폐쇄일자 ='99991231')
	 

    -- 소재지지역코드_IS481
    AND     isnull(A.지역코드,'') LIKE @지역+'%'

    AND     isnull(A.주소,'') LIKE '%'+@주소+'%'
	-- 20170322 s 점포명 추가
	AND		isnull(A.점포명,'') LIKE '%'+@점포명+'%'

    ORDER BY A.순서3
    ;
END
 
  
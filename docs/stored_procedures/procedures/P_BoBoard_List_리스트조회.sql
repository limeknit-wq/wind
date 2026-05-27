-- =============================================
-- Author:		IC,Kim
-- Create date: 2016.09.29
-- Description:	게시판 글리스트 조회
--				

-- EXEC P_BoBoard_List_리스트조회 '00003','3','00030','120006'
-- =============================================
CREATE PROCEDURE [dbo].[P_BoBoard_List_리스트조회]
  @BOARD_ID		AS NVARCHAR(10)='' -- 게시판 아이디.
, @TOPCNT       AS varchar(4)  =''   -- 페이지 글갯수
, @권한코드		AS NVARCHAR(10)=''
, @사원코드		AS NVARCHAR(10)=''
, @검색필드     AS NVARCHAR(50)=''
, @검색어       AS NVARCHAR(50)=''
, @카테고리     AS NVARCHAR(50)=''
 
AS
BEGIN
	 
	SET NOCOUNT ON;
	
	DECLARE @SQL NVARCHAR(MAX)=''
	DECLARE @Board_Table varchar(20) = 'BO_BOARD_'+@BOARD_ID
	 

   select p.IDX,p.ParentIDX, p.ParentSEQ, p.ParentLVL
      ,MAX(p.CATEGORY) as CATEGORY
	  ,MAX(p.USENOTICE) as USENOTICE
	  ,MIN(p.GSEQ) as GSEQ
	  ,MAX(p.NOTICEFROM) as NOTICEFROM
	  ,MAX(p.NOTICETO) as NOTICETO
	  ,MAX(p.USEIMPORTANT) as USEIMPORTANT
      ,MAX(p.NO_EMP) as NO_EMP
	  ,MAX(p.NM_KORNAME) as NM_KORNAME
	  , REPLICATE(' ', (ISNULL(p.ParentLVL,0)*4)) + MAX(p.TITLE) + CASE WHEN MAX(p.REPLYCOUNT) > 0 THEN ' ('+CONVERT(VARCHAR(10),MAX(p.REPLYCOUNT))+')' ELSE '' END AS TITLE 
	  ,MAX(p.nCnt) as nCnt
	  ,MAX(p.REPLYCOUNT) as REPLYCOUNT
	  ,MAX(p.READCOUNT) as READCOUNT
	  ,MAX(p.FILECOUNT) as FILECOUNT
	  ,MAX(p.MOVEGBN) as MOVEGBN
	  ,MAX(p.VOTE) as VOTE
	  ,MAX(p.REGDATE) as REGDATE 
	  ,MAX(p.BO_TYPE) as BO_TYPE
	  ,MAX(p.MOVIEURL) as MOVIEURL
from (
select top 2 a.IDX, a.ParentIDX, a.ParentSEQ , a.ParentLVL, a.CATEGORY ,a.USENOTICE ,isNull(a.GSEQ,99) AS GSEQ ,a.NOTICEFROM ,a.NOTICETO ,a.USEIMPORTANT
      ,a.NO_EMP ,b.사원명 NM_KORNAME, a.TITLE, a.MOVIEURL, 1 as nCnt
      ,(select count(*) from BO_REPLY_COMMENT where BOARD_ID = @BOARD_ID and idx = a.idx) AS REPLYCOUNT
      ,(select count(*) from BO_BOARD_HIS where BOARD_ID = @BOARD_ID and idx = a.idx) AS READCOUNT 
      ,(select count(*) from BO_BOARD_FILE where BOARD_ID = @BOARD_ID and idx = a.idx) AS FILECOUNT
      ,a.MOVEGBN
      ,a.VOTE, a.REGDATE
      ,'NOTICE' AS BO_TYPE
from BO_BOARD_00011 a
    ,사원마스터 b
where a.NO_EMP = b.사원코드
 and a.USENOTICE = 1
 and (convert(varchar(8),a.NOTICEFROM,112) <=  convert(varchar(8),getdate(),112))
 and (convert(varchar(8),a.NOTICETO,112) >=  convert(varchar(8),getdate(),112))
union
select a.IDX, a.ParentIDX, a.ParentSEQ, a.ParentLVL,a.CATEGORY ,a.USENOTICE ,99 AS GSEQ ,a.NOTICEFROM ,a.NOTICETO ,a.USEIMPORTANT
      ,a.NO_EMP ,b.사원명 NM_KORNAME, a.TITLE, a.MOVIEURL, 0 as nCnt
      ,(select count(*) from BO_REPLY_COMMENT where BOARD_ID = @BOARD_ID and idx = a.idx) AS REPLYCOUNT
      ,(select count(*) from BO_BOARD_HIS where BOARD_ID = @BOARD_ID and idx = a.idx) AS READCOUNT 
      ,(select count(*) from BO_BOARD_FILE where BOARD_ID = @BOARD_ID and idx = a.idx) AS FILECOUNT
      ,a.MOVEGBN
      ,a.VOTE, a.REGDATE
      ,case when ((convert(varchar(8),a.NOTICEFROM,112) <=  convert(varchar(8),getdate(),112)) and (convert(varchar(8),a.NOTICETO,112) >=  convert(varchar(8),getdate(),112))) then
	        case when a.USEIMPORTANT = '1' then 'IMPORT'
			     else case when (convert(varchar(8),a.REGDATE,112) =  convert(varchar(8),getdate(),112)) then 'NEW' 
				      else '' 
			     END
		    END
	     else case when (convert(varchar(8),a.REGDATE,112) =  convert(varchar(8),getdate(),112)) then 'NEW' 
				           else '' 
			     END
	   END AS BO_TYPE
from BO_BOARD_00011 a
    ,사원마스터 b
where a.NO_EMP = b.사원코드 and
    (('A' = isNull(a.READLEVEL,'A')) OR a.READLEVEL like '%'+@권한코드+'%' OR a.no_emp =@사원코드)
    and DELYN = 0
     AND @BOARD_ID IN (	SELECT BOARD_ID FROM BO_BOARD_ADMIN B WHERE BOARD_ID=@BOARD_ID AND (ISNULL(VIEWLEVEL,'') ='' OR VIEWLEVEL like '%'+@권한코드+'%'))
     AND ISNULL(@검색필드,'') LIKE '%'+isnull(@검색어,'')+'%'	 
     and ISNULL(CATEGORY,'') LIKE '%'+isnull(@카테고리,'')+'%'

) p
group by p.IDX, p.ParentIDX, p.ParentSEQ,p.ParentLVL, p.REGDATE
ORDER BY nCnt DESC, GSEQ ASC,p.ParentIDX desc,p.ParentSEQ, REGDATE DESC					

 





END



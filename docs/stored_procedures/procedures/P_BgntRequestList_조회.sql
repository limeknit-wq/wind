
/*
  - 전산개발요청 SP
  - 게시판모듈을 이용하여, 전산개발요청화면을 작성
  - 작성자 : 최지은
  - 작업일 : 2016.06.07

  P_BgntRequestList_조회
*/
CREATE proc [dbo].[P_BgntRequestList_조회]
 @권한 nvarchar(20) = ''
,@카테고리 nvarchar(20) = ''
,@검색필드 nvarchar(20) = ''
,@검색어  nvarchar(20)  = ''
,@NOTICENUM int = 0
as
set nocount on

select p.IDX 
      ,MAX(p.CATEGORY) as CATEGORY
	  ,MAX(p.USENOTICE) as USENOTICE
	  ,MIN(p.GSEQ) as GSEQ
	  ,MAX(p.NOTICEFROM) as NOTICEFROM
	  ,MAX(p.NOTICETO) as NOTICETO
	  ,MAX(p.USEIMPORTANT) as USEIMPORTANT
      ,MAX(p.NO_EMP) as NO_EMP
	  ,MAX(p.사원명) as NM_KORNAME
	  ,MAX(p.TITLE) as TITLE
	  ,MAX(p.nCnt) as nCnt
	  ,MAX(p.REPLYCOUNT) as REPLYCOUNT
	  ,MAX(p.READCOUNT) as READCOUNT
	  ,MAX(p.FILECOUNT) as FILECOUNT
	  ,MAX(p.MOVEGBN) as MOVEGBN
	  ,MAX(p.VOTE) as VOTE
	  ,MAX(p.REGDATE) as REGDATE 
	  ,MAX(p.BO_TYPE) as BO_TYPE
	  ,MAX(p.요청일) as REQ_DATE
	  ,MAX(p.개발완료일) as REQEND_DATE
	  ,MAX(p.상태) as REQ_STATUS
	  ,MAX(p.메뉴) as REQ_MENU
from (
select top 5 a.IDX ,a.CATEGORY ,a.USENOTICE ,isNull(a.GSEQ,99) AS GSEQ ,a.NOTICEFROM ,a.NOTICETO ,a.USEIMPORTANT
      ,a.NO_EMP ,b.사원명, a.TITLE, 1 as nCnt
      ,(select count(*) from BO_BOARD_COMMENT where BOARD_ID = '00004' and idx = a.idx) AS REPLYCOUNT
      ,(select count(*) from BO_BOARD_HIS where BOARD_ID = '00004' and idx = a.idx) AS READCOUNT 
      ,(select count(*) from BO_BOARD_FILE where BOARD_ID = '00004' and idx = a.idx) AS FILECOUNT
      ,a.MOVEGBN
      ,a.VOTE, a.REGDATE
      ,'NOTICE' AS BO_TYPE
	  , '' as 요청일
	  ,'' as 개발완료일
	  ,'' as 상태
	  ,'' as 메뉴
	  ,'' as 개발자
from BO_BOARD_00004 a
    ,사원마스터 b
where a.NO_EMP = b.사원코드
 and a.USENOTICE = 1
 and (convert(varchar(8),a.NOTICEFROM,112) <=  convert(varchar(8),getdate(),112))
 and (convert(varchar(8),a.NOTICETO,112) >=  convert(varchar(8),getdate(),112))
union
select a.IDX ,a.CATEGORY ,a.USENOTICE ,99 AS GSEQ ,a.NOTICEFROM ,a.NOTICETO ,a.USEIMPORTANT
      ,a.NO_EMP ,b.사원명, a.TITLE, 0 as nCnt
      ,(select count(*) from BO_BOARD_COMMENT where BOARD_ID = '00004' and idx = a.idx) AS REPLYCOUNT
      ,(select count(*) from BO_BOARD_HIS where BOARD_ID = '00004' and idx = a.idx) AS READCOUNT 
      ,(select count(*) from BO_BOARD_FILE where BOARD_ID = '00004' and idx = a.idx) AS FILECOUNT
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
	    , REQ_DATE as 요청일
	,REQEND_DATE as 개발완료일
	,REQ_STATUS as 상태
	,REQ_MENU as 메뉴
	, REQ_DEVSAWON as 개발자
from BO_BOARD_00004 a
    ,사원마스터 b
where a.NO_EMP = b.사원코드
 
--and (('A' = isNull(a.READLEVEL,'A')) OR a.READLEVEL like '%'+@권한+'%')
and DELYN = 0
/*
and (case @검색필드 when 'TITLE'          then TITLE 
                    WHEN 'CONTENTS'       THEN CONTENTS
					WHEN  'IDX'           THEN IDX
					WHEN  'REGEMP'        THEN b.사원명 
	  END) like '%'+@검색어+'%'
*/
 and isnull(CATEGORY,'') like  @카테고리+'%'

) p
group by p.IDX, p.REGDATE
ORDER BY nCnt DESC, GSEQ ASC, REGDATE DESC
						 	


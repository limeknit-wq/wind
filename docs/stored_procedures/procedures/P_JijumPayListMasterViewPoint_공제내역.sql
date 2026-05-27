/*
-- drop table BR_BRANCH_지점공제_공제내역
create table BR_BRANCH_지점공제_공제내역(
     일련번호       bigint identity(1,1) not null,	 
    [업적년월]     [nvarchar](6) NOT NULL,
	 지사코드       nvarchar(10) not null,
	[점포코드]     [nvarchar](10) NOT NULL,	 
	 공제명         nvarchar(80) not null,

	 공제구분       nvarchar(1) null,    -- 1:세전, 2:세후 
	 과세여부       nvarchar(1) null,     -- 1:과세, 2:비과세
	[공제금액]     [numeric](18, 0) NOT NULL DEFAULT ((0)),
	[비고]         [nvarchar](100) NULL,
	[등록사원코드] [nvarchar](10) NOT NULL DEFAULT ('ADMIN'),
	[등록일자]     [datetime] NOT NULL DEFAULT (getdate()),
	[수정사원코드] [nvarchar](10) NOT NULL DEFAULT ('ADMIN'),
	[수정일자]     [datetime] NOT NULL DEFAULT (getdate()),
	primary key(일련번호,업적년월,지사코드,점포코드)
)
 
 -- 지점수수료내역총괄 화면의 공제추가 : 지사에서,  건별등록 및, 엑셀업로드.
 -- made by ic,Kim 
 -- 2017.03.21
*/
 
-- P_JijumPayListMasterViewPoint_공제내역 'S',0,'201702','','0000000001'

CREATE proc [dbo].[P_JijumPayListMasterViewPoint_공제내역]
  @구분     as varchar(1) =''
, @일련번호 AS BIGINT = 0
, @업적년월 AS NVARCHAR(6) =''
, @지사코드 as nvarchar(10) =''
, @점포코드 AS NVARCHAR(10) =''
, @공제명   AS NVARCHAR(80) =''
, @공제구분 AS NVARCHAR(1)  =''
, @과세여부 AS NVARCHAR(1)  =''
, @공제금액 AS NUMERIC(18, 0) = 0
, @비고     AS NVARCHAR(100)  =''
, @등록사원코드 AS NVARCHAR(10) =''
as
  set nocount on;

  if @구분 = 'S'
     
	   select a.*, b.지사명,b.지점명 as 점포명 from  BR_BRANCH_지점공제_공제내역 a
	      inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) b on a.점포코드 = b.점포코드 
        where 업적년월 = @업적년월


  if @구분 in ('I','U') begin

      if exists(select 'x' from BR_BRANCH_지점공제_공제내역 where 일련번호 = @일련번호 ) 

	     update a
		    set   공제명       = @공제명
				, 공제구분     = @공제구분
				, 과세여부     = @과세여부
				, 공제금액     = @공제금액
				, 비고         = @비고 
				, 수정사원코드 = @등록사원코드
				, 수정일자     = getdate()
          from  BR_BRANCH_지점공제_공제내역 a
		 where  일련번호 = @일련번호 
			
      else
	     insert into BR_BRANCH_지점공제_공제내역( 
						  업적년월
                        , 지사코드
						, 점포코드
						, 공제명
						, 공제구분
						, 과세여부
						, 공제금액
						, 비고
						, 등록사원코드
						, 등록일자
						, 수정사원코드
						, 수정일자)
                 select   @업적년월
				        , @지사코드  
						, @점포코드
						, @공제명
						, @공제구분
						, @과세여부
						, @공제금액
						, @비고
						, @등록사원코드
						, getdate()
						, @등록사원코드
						, getdate()

  end

  if @구분 = 'D'
        delete from BR_BRANCH_지점공제_공제내역 where 일련번호 = @일련번호 

  if @구분 = 'E'  -- 엑셀양식 자료 받기....

	  select @업적년월 업적년월, 지사 as 지사코드, 지사명, 점포코드, 점포명,  '1:세전,2:세후' 공제구분,
			 '지사지정 공제명' 공제명, '1:예, 2:아니오' 과세여부, 0 공제금액, '[공제구분,과세여부]는 1 , 2 번중 선택해서 넣으세요' 비고
		from 점포마스터v 
	   where 지사 = @지사코드 
		 and 점포코드 <> 지사 
		 and 점포레벨='5' 
		 and 사용여부 ='T'


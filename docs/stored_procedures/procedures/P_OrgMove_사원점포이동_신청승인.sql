 

/********************************************************************************
* PROCEDURE Name:  [P_사원조직변경]
* author        :  IC,KIM
* version       :  1.0
* Created       :  2017.01.19
* Modify        :  
* Overview      :  사원조직 변경처리...승인처리하는 로직추가
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/
/*
select * 
--  delete
 from  사원점포이동_신청 --where 일련번호 =13

select * 
--  delete 
from 사원점포이동_상세

*/

-- P_OrgMove_사원점포이동_신청승인  N'J',N'20170306',NULL,NULL,NULL,NULL,N'ADMIN',NULL,NULL,NULL,NULL,N'12',N'T'

CREATE procedure [dbo].[P_OrgMove_사원점포이동_신청승인]
	@GBN             varchar(1) = '',  -- M:신청, I:등록, C:승인, D:삭제, L:리스트

	@신청일자        varchar(8) = '' ,
	@현재조직코드    varchar(10) = '',
	@이동조직코드    varchar(10) = '',
	@SPIN조직코드    varchar(10) = '',

	@사원코드        varchar(10) = '',  -- 사원코드
	@조직변경년월    varchar(6) = '',   -- 발령기준년월.. 
	@등록사원코드    varchar(10) = '',   -- 변경사원
	@일련번호        int = 0,
	
	@점포코드        varchar(10) = '', -- 조회용.

	@신청조회시작일  varchar(8)='',
	@신청조회종료일  varchar(8)='',
	@신청일련번호    int =0,
	@지사장승인여부  varchar(1) = '' ,    -- T/F
	@본사승인        varchar(1) = '' ,    -- T/F   
	@지사승인        varchar(1) = ''      -- T/F
as
  
set nocount on;

declare @ERR_메시지   varchar(500)
declare @DT_FROM2  varchar(8),
        @DT_TO_CHK varchar(6)

 
if (isnull(@신청일자,'')='') set @신청일자 = convert(varchar(8),getdate(),112)
      
set @DT_FROM2 = @조직변경년월+ '01'
set @DT_TO_CHK = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)

set @본사승인 = isnull(@본사승인,'');
set @지사승인 = isnull(@지사승인,'');

declare @회사코드   varchar(10)='',
        @사업단     varchar(10)='',
		@본부       varchar(10)='', 
		@지점       varchar(10)='',  
		@센터       varchar(10)='',
		@팀         varchar(10)='' 
		 

if @GBN = 'M' begin

		  if NOT EXISTS(select 'x' from 점포마스터 where 점포코드 = @이동조직코드 ) begin
			  set @ERR_메시지 = '  등록된 조직이 아닙니다. 조직 확인후 다시 등록하세요 !! ' 
			  Raiserror(@ERR_메시지,16, 1, '', '', '')
			  return 
		   end

		 select       @회사코드  =isnull(회사코드  ,''),
					  @사업단    =isnull(사업단    ,''),
					  @본부      =isnull(본부      ,''), 
					  @지점      =isnull(지점      ,''),
					  @센터      =isnull(센터      ,''),
					  @팀        =isnull(팀        ,'') 
			   from 점포마스터v 
			  where 점포코드 = @이동조직코드 
	   
		 -- 맨마직막 조직이 변경하려는 조직과 같을경우..처리..
		 if exists ( select 'x' from 사원마스터V a where a.사원코드 = @사원코드 and a.직상점포코드 = @이동조직코드)
			 begin
				 set @ERR_메시지 = '  이미 변경반영된 점포조직입니다. 점포조직 확인후 다시 등록하세요 !! ' 
				  Raiserror(@ERR_메시지,16, 1, '', '', '')
				  return 
			 end
	   
	

     -- 팀이동 룰생성
	--   1. 신청일자 + 기존조직코드 + 이동조직코드 , 일련번호 ==> Key 로 사용.
	--     : 1일 1회로 제한
     --  2. 관리자가 미승인건에 한하여 삭제가능

	     if not Exists(select 'x' from 사원점포이동_신청 where 신청일자 = @신청일자 and 현재조직코드 = @현재조직코드 and 이동조직코드 = @이동조직코드) 
		 /*begin
		          set @ERR_메시지 = '  당일 동일한 점포이동 신청내역이 있습니다. 신청내역 확인후 다시 등록하세요 !! ' 
				  Raiserror(@ERR_메시지,16, 1, '', '', '')
				  return 
		 end
		 else*/
		 begin

		          insert into 사원점포이동_신청(신청일자, 현재조직코드, 이동조직코드, SPIN조직코드, 조직변경년월, 접수사원코드, 현재지사코드, 이동지사코드, 등록사원코드, 수정사원코드)
				  select   @신청일자, @현재조직코드 , @이동조직코드 , @SPIN조직코드 
				         , @조직변경년월
						 , @등록사원코드
						 , (select 지점 from 점포마스터V where 점포코드 = @현재조직코드 ) 현재지사코드 
			             , (select 지점 from 점포마스터V where 점포코드 = @이동조직코드 ) 이동지사코드 
				         , @등록사원코드
				         , @등록사원코드 

		 end
	 

		--	select * from 사원점포이동_신청  
			  
 end

 
if @GBN = 'I' begin  -- 상세등록..

    declare @신청일련번호2  int

		  if NOT EXISTS(select 'x' from 점포마스터 where 점포코드 = @이동조직코드 ) begin
			  set @ERR_메시지 = '  등록된 조직이 아닙니다. 조직 확인후 다시 등록하세요 !! ' 
			  Raiserror(@ERR_메시지,16, 1, '', '', '')
			  return 
		   end

		 select   @회사코드  =isnull(회사코드  ,''),
				  @사업단    =isnull(사업단    ,''),
				  @본부      =isnull(본부      ,''), 
				  @지점      =isnull(지점      ,''),
				  @센터      =isnull(센터      ,''),
				  @팀        =isnull(팀        ,'') 
			   from 점포마스터v 
			  where 점포코드 = @이동조직코드 
	   
		 -- 맨마직막 조직이 변경하려는 조직과 같을경우..처리..
		 if exists ( select 'x' from 사원마스터V a where a.사원코드 = @사원코드 and a.직상점포코드 = @이동조직코드)
			 begin
				 set @ERR_메시지 = '  이미 변경반영된 점포조직입니다. 점포조직 확인후 다시 등록하세요 !! ' 
				  Raiserror(@ERR_메시지,16, 1, '', '', '')
				  return 
			 end
	   
	

     -- 팀이동 룰생성
	--   1. 신청일자 + 기존조직코드 + 이동조직코드 , 일련번호 ==> Key 로 사용.
	--     : 1일 1회로 제한
     --  2. 관리자가 미승인건에 한하여 삭제가능

        select @신청일련번호2 = max(일련번호) from 사원점포이동_신청 where 신청일자 = @신청일자 and 현재조직코드 = @현재조직코드 and 이동조직코드 = @이동조직코드 
		

		if (@신청일련번호2 is null)
		 begin
		          set @ERR_메시지 = '  신청내용에 오류가 있습니다.  확인후 다시 등록하세요 !! ' 
				  Raiserror(@ERR_메시지,16, 1, '', '', '')
				  return 
		 end
		 else 
		   begin
		    

		          insert into 사원점포이동_상세( 신청일련번호, 사원코드, 조직변경년월
				                                ,신청일자, 현재조직코드, 이동조직코드 , SPIN조직코드
												,현재지사코드, 이동지사코드 
												,등록사원코드, 수정사원코드)
				  select   @신청일련번호2
				         , @사원코드 
						 , @조직변경년월
						  
				         , @신청일자, @현재조직코드, @이동조직코드  , @SPIN조직코드
						 , 지점 
			             , (select 지점 from 점포마스터V where 점포코드 = @이동조직코드 ) 이동지사코드 				         
				         , @등록사원코드,@등록사원코드
			        from 사원마스터v
				   where 사원코드 = @사원코드  
					 and not exists(select 'x' from  사원점포이동_상세 where 신청일련번호 = @신청일련번호2 and 사원코드 = @사원코드 )
		 end
	
			
			  
			  
 end

 if @GBN = 'J' begin  -- 지사장 승인처리

        update a
		  set 지사장승인여부 = @지사장승인여부,
		      지사장승인일자 = case when @지사장승인여부 = 'T' then convert(varchar(8),getdate(),112) else NULL end,
			  지사장사원코드 = @등록사원코드,
			  수정일자     = getdate()
		 from 사원점포이동_신청 a
		where 일련번호 = @신청일련번호 

		-- exec P_사원점포변경이력 'P',@사원코드,@직상점포코드,@조직변경년월,@등록사원코드
		  
 end

 if @GBN = 'C' begin  -- 본사, 승인처리

        update a
		  set 승인여부 = 'T',
		      승인일자 = convert(varchar(8),getdate(),112),
			  승인사원코드 = @등록사원코드,
			  수정일자     = getdate()
		 from 사원점포이동_신청 a
		where 일련번호 = @신청일련번호
		  and 승인여부 = 'F'

		update a
		  set 승인여부 = 'T',
		      승인일자 = convert(varchar(8),getdate(),112),
			  승인사원코드 = @등록사원코드,
			  수정일자     = getdate()
		 from 사원점포이동_상세 a
		where 일련번호 = @일련번호 
		  and 신청일련번호 = @신청일련번호 
		   
		 -- @SPIN조직코드 처리  2019.05.25 적용.
		 /*
		 if ( isnull(@SPIN조직코드,'')  <> '') begin

				 update a
					set SPIN조직코드 = @SPIN조직코드
					   ,분할모지점MP코드 = 
						  ( select 사원코드 from 점포_수수료지사장이력 where 점포코드 = @SPIN조직코드 and 구분 = 'MP' and @조직변경년월 between 시작년월 and 종료년월 )
					   ,지점분할적용년월 = @조직변경년월
					   ,지점분할작업일자 = convert(varchar(8),getdate(),112)
					   ,SPIN_점포이동상세번호 = @신청일련번호
					from 사원_상세1 a
				 where 사원코드 = @사원코드 

        end
		*/
		-- select * from 사원_상세1 where 사원코드 = '001533'

		 -- 조직변경이력생성...
		 exec P_사원점포변경이력 'P',@사원코드,@이동조직코드,@조직변경년월,@등록사원코드, '조직이동(본사)'

 end
 
  
 if @GBN = 'D' begin  -- 삭제처리
  
		delete from 사원점포이동_상세 where 일련번호 = @일련번호  
		  
 end
 
 if @GBN = 'L' begin  -- 신청리스트 조회
  
   select a.일련번호 신청일련번호, a.신청일자, a.조직변경년월, a.지사장승인여부, a.지사장승인일자
          , c.사업단명 +' > '+c.본부명 +'> '+   isnull(c.지점명,'') +' > '+isnull(c.센터명,'')+' > '+isnull(c.팀명,'') as 이동조직
		  , c2.사업단명+' > '+c2.본부명 +'> '+  isnull(c2.지점명,'') +' > '+isnull(c2.센터명,'') +' > '+isnull(c2.팀명,'') as 현재조직
		  , C3.본부명 +'> '+ isnull(C3.점포명,'') as SPIN조직명		  
		  , c.지점 이동팀 , c.본부 이동지사, a.등록사원코드
		  , d.사원명 신청사원명 , a.승인여부, a.승인일자 ,a.비고
     from 사원점포이동_신청 a  
		 inner join 점포마스터v c on c.점포코드 = a.이동조직코드 
		 inner join 점포마스터v c2 on c2.점포코드 = a.현재조직코드
		 inner join 사원마스터 d on d.사원코드 = a.등록사원코드 
		 inner join F_ORG_TopDown_현시점(@점포코드) F on f.점포코드 = c.직상점포코드 
		 left outer join 점포마스터v c3 on c3.점포코드 = a.SPIN조직코드 
	 where convert(varchar(8),a.등록일자,112) between @신청조회시작일 and @신청조회종료일
	   and a.승인여부 like @본사승인+'%'
	   --and a.지사장승인여부 like @지사승인+'%' 
	order by a.등록일자 desc
	   
	/*  
  select a.*, b.본부명,b.지사명,b.지점명,b.팀명, c.본부명 이동할_본부, c.지사명 이동할_지사,c.지점명 이동할_지점, c.팀명 이동할_팀
     from 사원점포변경이력_승인처리 a 
     inner join 사원마스터v  b on a.사원코드 = b.사원코드 
	 left outer join 점포마스터v c on c.점포코드 = a.이동팀코드 

	 */
	  
 end
 
 if @GBN = 'S' begin  -- 이동할 사원리스트 조회...상세

   select '0' 체크, a.일련번호, a.조직변경년월 , a.사원코드, b.사원명 이동사원명 ,
          c.팀 직상점포, c.팀명 이동팀명 , c.지점 이동지사, a.등록사원코드, d.사원명 신청사원명,
          bb.사업단명 +' > '+ bb.본부명 + ' > ' + isnull(bb.지점명,'') +' > '+isnull(bb.센터명,'')+' > '+isnull(bb.팀명,'') as 현재소속조직,
		  c.사업단명+  ' > '+ c.본부명  + ' > ' + isnull(c.지점명,'') +' > '+isnull(c.센터명,'')+' > '+isnull(c.팀명,'') as 이동할조직,
		  C3.점포명 as SPIN조직명,	 a.SPIN조직코드,
		  a.승인여부,
		  a.승인일자 , a.신청일련번호, a.이동조직코드 , (select 지사장승인일자 from 사원점포이동_신청 where 일련번호 = a.신청일련번호) as 지사장승인일자
     from 사원점포이동_상세 a 
		 inner join 사원마스터v  b on a.사원코드 = b.사원코드 
		 inner join 점포마스터v bb on bb.점포코드 = a.현재조직코드 
		 inner join 점포마스터v c on c.점포코드 = a.이동조직코드 
		 inner join 사원마스터 d on d.사원코드 = a.등록사원코드 
		 inner join F_ORG_TopDown(@점포코드) F on f.점포코드 = c.직상점포코드  
		 left outer join 점포마스터v c3 on c3.점포코드 = a.SPIN조직코드
	 where a.신청일련번호      =   @신청일련번호 
	   --and c.팀           = @이동조직코드
	   --and a.등록사원코드 = @등록사원코드
 end
    
   	  
		/*	 
		   -- drop table 사원점포이동_신청
		   create table 사원점포이동_신청(
			일련번호           int  identity(1,1) not null,

			신청일자           varchar(8) not null,
			현재조직코드       varchar(10) not null,
			이동조직코드       varchar(10) not null,

			조직변경년월       varchar(6)  not null,
			접수사원코드       varchar(10) not null,
			 			
			현재지사코드       varchar(10) null,
			이동지사코드       varchar(10) null,  
			
			지사장사원코드     varchar(10) null,
			지사장승인여부     varchar(1)  null  default 'F',  -- T/F
			지사장승인일자     varchar(8)  null,

			승인사원코드       varchar(10) null,
			승인일자           varchar(8)  null,
			승인여부           varchar(1)  null default 'F',   -- T/F

			등록사원코드       varchar(10) null,
			등록일자           datetime not null default getdate(),
			수정사원코드       varchar(10) null,
			수정일자           datetime not null default getdate(),
			primary key (일련번호,신청일자,현재조직코드,이동조직코드)
			)

			-- drop table 사원점포이동_상세
			create table 사원점포이동_상세(
			일련번호           int  identity(1,1) not null,
			신청일련번호       int  not null,
			사원코드           varchar(10) not null,

			조직변경년월       varchar(6)  not null,
			신청일자           varchar(8) not null,
			현재조직코드       varchar(10) not null,
			이동조직코드       varchar(10) not null,			
			 
			현재지사코드       varchar(10) null,
			이동지사코드       varchar(10) null,   
			 
			--처리사원코드       varchar(10) null,
			승인사원코드       varchar(10) null,
			승인일자           varchar(8)  null,
			승인여부           varchar(1)  null default 'F',   -- T/F

			등록사원코드       varchar(10) null,
			등록일자           datetime not null default getdate(),
			수정사원코드       varchar(10) null,
			수정일자           datetime not null default getdate(),
			primary key (일련번호,신청일련번호,사원코드)
			)
			*/




   	  -- /// 조직변경이력 생성 
      
		  -- SELECT * FROM 사원점포변경이력
		  /*
		   -- drop table 사원점포변경이력_승인처리
		   create table 사원점포변경이력_승인처리(
			일련번호           int  identity(1,1) not null,
			사원코드           varchar(10) not null,
			조직변경년월       varchar(6)  not null,
			현재팀코드         varchar(10) null,
			이동팀코드         varchar(10) null, -- 직상점포코드
			이동지사코드       varchar(10) null,    
			처리사원코드       varchar(10) null,
			승인사원코드       varchar(10) null,
			승인일자           varchar(8)  null,
			승인여부           varchar(1)  null default 'F',   -- T/F
			등록사원코드       varchar(10) null,
			등록일자           datetime not null default getdate(),
			수정사원코드       varchar(10) null,
			수정일자           datetime not null default getdate(),
			primary key (일련번호,사원코드,조직변경년월)
			)
			*/
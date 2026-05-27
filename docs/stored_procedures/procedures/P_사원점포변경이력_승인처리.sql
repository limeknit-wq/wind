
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

  --  P_사원점포변경이력_승인처리 'L','216726','0000001874','201602','ADMIN'
 

 -- EXEC P_사원점포변경이력_승인처리  'S',NULL,'0000000940','201702',N'ADMIN',NULL,N'0000000001','ADMIN'

CREATE procedure [dbo].[P_사원점포변경이력_승인처리]
	@GBN             varchar(1) = '',  -- I:등록, C:승인, D:삭제, L:리스트
	@사원코드        varchar(10) = '',  -- 사원코드
	@직상점포코드    varchar(10) = '',  -- 상위조직코드	
	@조직변경년월    varchar(6) = '',   -- 발령기준년월.. 
	@등록사원코드    varchar(10) = '',   -- 변경사원
	@일련번호        int = 0,
	@점포코드        varchar(10) = '',
	@신청사원코드    varchar(10) = '',

	@신청조회시작일  varchar(8)='',
	@신청조회종료일  varchar(8)=''

as
  
set nocount on;

declare @ERR_메시지   varchar(500)
declare @DT_FROM2  varchar(8),
        @DT_TO_CHK varchar(6)

 

      
set @DT_FROM2 = @조직변경년월+ '01'
set @DT_TO_CHK = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)

declare @회사코드   varchar(10)='',
        @사업단     varchar(10)='',
		@본부       varchar(10)='', 
		@지점       varchar(10)='',  
		@센터       varchar(10)='',
		@팀         varchar(10)='' 
		 

if @GBN = 'I' begin

		  if NOT EXISTS(select 'x' from 점포마스터 where 점포코드 = @직상점포코드 ) begin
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
			  where 점포코드 = @직상점포코드 
	   
		 -- 맨마직막 조직이 변경하려는 조직과 같을경우..처리..
		 if exists ( select 'x' from 사원마스터 a where a.사원코드 = @사원코드 and a.직상점포 = @직상점포코드)
			 begin
				 set @ERR_메시지 = '  이미 변경반영된 점포조직입니다. 점포조직 확인후 다시 등록하세요 !! ' 
				  Raiserror(@ERR_메시지,16, 1, '', '', '')
				  return 
			 end
	   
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

			insert into 사원점포변경이력_승인처리(사원코드, 조직변경년월, 현재팀코드, 이동팀코드, 이동지사코드, 처리사원코드,등록사원코드,수정사원코드)
			select @사원코드, @조직변경년월, 팀, @직상점포코드,
			       (select 지사 from 점포마스터 where 점포코드 = @직상점포코드 ) 이동지점코드,
				   @등록사원코드,@등록사원코드,@등록사원코드
			 from 사원마스터v where 사원코드 = @사원코드  
			  
			  
 end

 if @GBN = 'C' begin  -- 승인처리

        update a
		  set 승인여부 = 'T',
		      승인일자 = convert(varchar(8),getdate(),112),
			  승인사원코드 = @등록사원코드,
			  수정일자     = getdate()
		 from 사원점포변경이력_승인처리 a
		where 일련번호 = @일련번호 

		 exec P_사원점포변경이력 'P',@사원코드,@직상점포코드,@조직변경년월,@등록사원코드
		  
 end
 
 

 if @GBN = 'D' begin  -- 삭제처리
  
		delete from 사원점포변경이력_승인처리 where 일련번호 = @일련번호 and 사원코드 =@사원코드
		  
 end
 
 if @GBN = 'L' begin

 
   select distinct 조직변경년월 as 신청년월, c.지점명 +' > '+c.팀명 as 이동조직, d.사원명 신청사원명 , c.팀 이동팀 , c.지점 이동지사, a.등록사원코드
     from 사원점포변경이력_승인처리 a 
		 inner join 사원마스터v  b on a.사원코드 = b.사원코드 
		 inner join 점포마스터v c on c.점포코드 = a.이동팀코드 
		 inner join 사원마스터 d on d.사원코드 = a.등록사원코드 
		 inner join F_ORG_TopDown_현시점(@점포코드) F on f.점포코드 = c.지점 
	 where convert(varchar(8),a.등록일자,112) between @신청조회시작일 and @신청조회종료일
	order by a.조직변경년월 desc
	 
	/*  
  select a.*, b.본부명,b.지사명,b.지점명,b.팀명, c.본부명 이동할_본부, c.지사명 이동할_지사,c.지점명 이동할_지점, c.팀명 이동할_팀
     from 사원점포변경이력_승인처리 a 
     inner join 사원마스터v  b on a.사원코드 = b.사원코드 
	 left outer join 점포마스터v c on c.점포코드 = a.이동팀코드 

	 */
	  
 end
 
 if @GBN = 'S' begin  -- 이동할 사원리스트 조회...

   select '0' 체크, a.일련번호, a.조직변경년월 , a.사원코드, b.사원명 이동사원명 , c.팀 직상점포, c.팀명 이동팀명 , c.지점 이동지사, a.등록사원코드,d.사원명 신청사원명,
          bb.본부명+' > '+bb.지점명 +' > '+bb.팀명 as 현재소속조직,
		  c.본부명+' > '+c.지점명 +' > '+c.팀명 as 이동할조직,
		  a.승인여부,
		  a.승인일자 
     from 사원점포변경이력_승인처리 a 
		 inner join 사원마스터v  b on a.사원코드 = b.사원코드 
		 inner join 점포마스터v bb on bb.점포코드 = a.현재팀코드 
		 inner join 점포마스터v c on c.점포코드 = a.이동팀코드 
		 inner join 사원마스터 d on d.사원코드 = a.등록사원코드 
		 inner join F_ORG_TopDown_현시점(@점포코드) F on f.점포코드 = c.지점 
	 where 조직변경년월      = @조직변경년월 
	   and c.팀           = @직상점포코드
	   and a.등록사원코드 = @신청사원코드
 end
   

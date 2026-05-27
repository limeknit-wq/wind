
/********************************************************************************
* PROCEDURE Name:  [P_사원조직변경]
* author        :  IC,KIM
* version       :  2.0
* Created       :  2016.11.19
* Modify        :  
* Overview      :  사원조직 변경처리... 이관시 누락된건 처리
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/

  --   P_DB이관_06_사원정보관련셋팅3_지사변경이력 'P','211691','0000001908','201609','ADMIN'


CREATE procedure [dbo].[P_DB이관_06_사원정보관련셋팅3_지사변경이력]
	@GBN             varchar(1) = '',  -- 개인한명..처리.
	@사원코드        varchar(10) = '',  -- 사원코드

	@직상점포코드    varchar(10) = '',  -- 상위조직코드	: 팀코드
	--@직상지점코드    varchar(10) = '',  -- 지점코드	
	--@직상지사코드    varchar(10) = '',  -- 지사코드 

	@조직변경년월  varchar(6) = '',     -- 발령기준년월.. 
	@등록사원코드    varchar(10) = ''   -- 변경사원
as
  

declare @ERR_메시지   varchar(500)
declare @DT_FROM2  varchar(8),
        @DT_TO_CHK varchar(6)

   if NOT EXISTS(select 'x' from 점포마스터 where 점포코드 = @직상점포코드 ) begin
      set @ERR_메시지 = '  등록된 조직이 아닙니다. 조직 확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, 1, '', '', '')
	  return 
   end

      
set @DT_FROM2 = @조직변경년월+ '01'
set @DT_TO_CHK = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)

declare @회사코드   varchar(10)='',
        @채널       varchar(10)='',
		@본부       varchar(10)='',
		@사업단     varchar(10)='',
		@지사       varchar(10)='',  
		@지점       varchar(10)='',
		@팀         varchar(10)='',
		@점포코드01 varchar(10)='',
		@점포코드02 varchar(10)='',
		@점포코드03 varchar(10)='',
		@점포코드04 varchar(10)=''

if @GBN = 'P'  -- '개인'
begin

 select  @회사코드  =isnull(회사코드  ,''),
			  @채널      =isnull(채널      ,''),
			  @본부      =isnull(본부      ,''),
			  @사업단    =isnull(사업단    ,''),
			  @지사      =isnull(지사      ,''),
			  @지점      =isnull(지점      ,''),
			  @팀        =isnull(팀        ,''),
			  @점포코드01=isnull(점포코드01,''),
			  @점포코드02=isnull(점포코드02,''),
			  @점포코드03=isnull(점포코드03,''),
			  @점포코드04=isnull(점포코드04,'')
	   from 점포마스터 
	  where 점포코드 = @직상점포코드 

 -- 맨마직막 조직이 변경하려는 조직과 같을경우..처리..
 /*if exists ( select 'x' from 사원마스터 a where a.사원코드 = @사원코드 and 지사 = @직상지사코드 and 지점 = @직상지점코드 and a.직상점포 = @직상점포코드)
	 begin
		 set @ERR_메시지 = '  이미 변경반영된 점포조직입니다. 점포조직 확인후 다시 등록하세요 !! ' 
		  Raiserror(@ERR_메시지,16, 1, '', '', '')
		  return 
	 end
*/
     

 -- 해당월에 변경건이 있는지 체크...
 if exists ( select 'x' from 사원점포변경이력 a where a.사원코드 = @사원코드 and a.종료년월 = @DT_TO_CHK)	
  begin
   
	 begin Tran
		-- set @ERR_메시지 = '  해당월에 이미 변경된 점포조직이 있습니다.  점포조직 확인후 다시 등록하세요 !! ' 
		--  Raiserror(@ERR_메시지,16, 1, '', '', '')
		--  return 
		   
         -- 해당월거 있으면, 최종자료로 업데이트처리...
		 update a 
		    set 회사코드 = @회사코드 ,
			    채널     = @채널,
				본부     = @본부,
				사업단   = @사업단,
				지사     = @지사,
				지점     = @지점,
				팀       = @팀,
				점포코드01 = @점포코드01,
				점포코드02 = @점포코드02,
				점포코드03 = @점포코드03,
				점포코드04 = @점포코드04,
				직상점포코드 = @직상점포코드 
		   from 사원점포변경이력 a 
          where a.사원코드 = @사원코드		   
	        and a.일련번호 = ( select max(일련번호) from 사원점포변경이력 b
		                        where b.사원코드 = a.사원코드
							  )
             
			 update a set  
	            직상점포   = @직상점포코드,
	            점포코드   = @지점,
			    회사코드   = @회사코드  ,
	            채널       = @채널      ,
			    본부       = @본부      ,
			    사업단     = @사업단    ,
			    지사       = @지사      ,
			    지점       = @지점      ,
			    팀         = @팀        ,
			    점포코드01 = @점포코드01,
			    점포코드02 = @점포코드02,
			    점포코드03 = @점포코드03,
			    점포코드04 = @점포코드04, 
			    최종조직변경일= @조직변경년월
	       from 사원마스터 a
	      where a.사원코드 = @사원코드 

	  if @@ERROR > 0 begin
		 rollback tran
	  end
	  else begin
		 COMMIT TRAN
	  end

 end

 else begin
   begin Tran
  -- /// 조직변경이력 생성
   update a
      set a.종료년월 = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)
     from 사원점포변경이력 a
    where a.사원코드 = @사원코드
	  and a.일련번호 = ( select max(일련번호) from 사원점포변경이력 b
		                  where b.사원코드 = a.사원코드)
   
  -- SELECT * FROM 사원점포변경이력

   insert 사원점포변경이력
          (사원코드, 시작년월,종료년월,변경일자,변경구분,변경사유,회사코드,채널,본부,사업단,지사,지점,
		   팀,점포코드01,점포코드02,점포코드03,점포코드04,직상점포코드,등록사원코드,등록일자,수정사원코드,수정일자  )
   select @사원코드,
          @조직변경년월,  --CONVERT(NVARCHAR(8), getDate(), 112),
		  '999912',
		  CONVERT(NVARCHAR(8), getDate(), 112),'00','사원개인조직변경', --DT_TO,DT_CHANGE,CHANGEGBN,REMARK,
		  회사코드,채널,본부,사업단,지사,지점,팀,점포코드01,점포코드02,점포코드03,점포코드04,@직상점포코드,
		  @등록사원코드,getdate(),--@DT_REGIST,
		  @등록사원코드,getdate() --@DT_MODIFY
	 from 점포마스터 where 점포코드 = @직상점포코드
  -- //////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
  -- 사원마스터에도 현재 조직으로 넣어준다...사원마스터 에는 항상 현재조직..
   
      update a set  
	            직상점포   = @직상점포코드,
	            점포코드   = @지점,
			    회사코드   = @회사코드  ,
	            채널       = @채널      ,
			    본부       = @본부      ,
			    사업단     = @사업단    ,
			    지사       = @지사      ,
			    지점       = @지점      ,
			    팀         = @팀        ,
			    점포코드01 = @점포코드01,
			    점포코드02 = @점포코드02,
			    점포코드03 = @점포코드03,
			    점포코드04 = @점포코드04, 
			    최종조직변경일= @조직변경년월
	    from 사원마스터 a
	   where a.사원코드 = @사원코드 
   --/////////////////////////////////////////////////////////////////////
	  if @@ERROR > 0 begin
		 rollback tran
	  end
	  else begin
		 COMMIT TRAN
	  end
  end

end


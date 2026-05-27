
/********************************************************************************
* PROCEDURE Name:  [P_조직변경]
* author        :  IC,KIM
* version       :  1.0
* Created       :  2016.01.19
* Modify        :  2016.10.
* Overview      :  하위조직이 있을경우, 해당 모든 조직이동 처리...
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/

  --  P_점포변경이력 'P','216726','0000001874','201602','ADMIN'
  -- P_점포변경이력 N'P',N'0000002106',N'0000002104',N'201609',N'신규등록',N'207896'

   /* 
   delete a from 점포변경이력 a where 점포코드 ='0000000905' and 종료년월='999912'
   update a set 종료년월='999912' from 점포변경이력 a where 점포코드 ='0000000905'  
  select * from 점포변경이력 a where 점포코드 ='0000000905'  
  select *  
  -- update a
     set 회사코드='0000000001',채널='',본부='0000000011',지사='0000000205',지점='0000000278',팀='0000000905',직상점포코드='0000000278'
  from 점포마스터 a where 점포코드 ='0000000905'
  */


CREATE procedure [dbo].[P_점포변경이력_하위조직]
	@GBN           varchar(1)  = 'P',    -- 처리구분.
	@점포코드      varchar(10) = '',     -- 조직코드	
	@직상점포코드  varchar(10) = '' ,    -- 상위조직코드
	@개편년월      varchar(6)  = '',     -- 개편년월.
	@하위_순서3    numeric(18,0) = 0,    -- 하위순서...
	@개편사유      varchar(50) = '',     -- 개편사유. 
	@변경사원      varchar(10) = ''     -- 변경사원
as
 

declare @ERR_메시지   varchar(500)
declare @DT_FROM2  varchar(8),
        @DT_TO_CHK varchar(6)
		

set @DT_FROM2 = @개편년월 + '01'
set @DT_TO_CHK = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)

   if NOT EXISTS(select 'x' from 점포마스터 where 점포코드 = @점포코드 ) begin
      set @ERR_메시지 = '  등록된 점포조직이 아닙니다. 조직 확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, -1, '', '', '')
	  return -1 
   end 
       
 -- 맨마직막 조직이 변경하려는 조직과 같을경우..처리..
 /*if exists ( select 'x' from 점포마스터 a where a.점포코드 = @점포코드 and 직상점포코드 = @직상점포코드)
 begin
     set @ERR_메시지 = '  이미 변경반영된 점포조직입니다. 점포조직 확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, -1, '', '', '')
	  return -1
 end
 */    
 -- 해당월에 변경건이 있는지 체크...
 if exists ( select 'x' from 점포변경이력 a where a.점포코드 = @점포코드 and a.시작년월 = @개편년월)
 begin
     set @ERR_메시지 = '  해당월에 이미 변경된 점포조직이 있습니다.  점포조직 확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, -1, '', '', '')
	  return -1
 end 

  -- 조직마스터에도 현재 조직으로 넣어준다...og_dept_mst 에는 항상 현재조직..  
 declare @회사코드   varchar(10)='',
          @사업단     varchar(10)='',
		  @본부       varchar(10)='', 
		  @지점       varchar(10)='',  
		  @센터       varchar(10)='',
		  @팀         varchar(10)='',
		  @점포코드01 varchar(10)='',
		  @점포코드02 varchar(10)='',
		  @점포코드03 varchar(10)='',
		  @점포코드04 varchar(10)='',
		  @점포코드_TEMP nvarchar(10) = '',  -- 임시, 조직코드 
		  @점포분류   nvarchar(5)='' ,		   

		  @변경전_사업단명 varchar(50),          
		  @변경전_본부명   varchar(50),                    
		  @변경전_지점명   varchar(50),  
		  @변경전_센터명   varchar(50),
		  @변경전_팀명     varchar(50),     
		  
		  @변경전_사업단 varchar(50),          
		  @변경전_본부   varchar(50),                    
		  @변경전_지점   varchar(50),  
		  @변경전_센터   varchar(50),
		  @변경전_팀     varchar(50),  
		  
		  @변경후_사업단명 varchar(50),          
		  @변경후_본부명   varchar(50),                    
		  @변경후_지점명   varchar(50),  
		  @변경후_센터명   varchar(50),
		  @변경후_팀명     varchar(50),     
		  
		  @변경후_사업단 varchar(50),          
		  @변경후_본부   varchar(50),                    
		  @변경후_지점   varchar(50),  
		  @변경후_센터   varchar(50),
		  @변경후_팀     varchar(50), 
		  
		  @변경일자 varchar(8) = convert(varchar(8), getdate(), 112),
		  @사원명   varchar(20)  ,
		  
		  @직급코드 varchar(10),
		  @직책코드 varchar(10),
		  @직책위임월 varchar(6) ,

		  @점포레벨   varchar(5)='', 
		  @순서3      numeric(18,0)=0,
		  @직상순서3  numeric(18,0)=0


-- 상위조직코드 찾기.. 
		       if not Exists(select 'x' from 점포마스터 where 점포코드 =  @직상점포코드 ) 
			   begin
   				  Raiserror(' 상위 점포조직이 없습니다....',16, 1, '', '', '')
				  return
				end
			
			     set @점포코드_TEMP = @점포코드 

				  select
				      @변경전_사업단명 = 사업단명,
				      @변경전_본부명   = 본부명,                   
		              @변경전_지점명   = 지점명, 
					  @변경전_센터명   = 센터명,    
		              @변경전_팀명     = 팀명,     
		              
		              @변경전_사업단  = 사업단,
					  @변경전_본부    = 본부,
		              @변경전_지점    = 지점,
		              @변경전_센터    = 센터,
		              @변경전_팀      = 팀
				 from 점포마스터v
				where 점포코드 =  @점포코드 -- 현재 조직코드.... 

				-- 변경조직...
				 select
				      @회사코드  =isnull(회사코드  ,''),
					  @사업단    =isnull(사업단    ,''),
					  @본부      =isnull(본부      ,''), 
					  @지점      =isnull(지점      ,''),
					  @센터      =isnull(센터      ,''),
					  @팀        =isnull(팀        ,''),
					  @점포코드01=isnull(점포코드01,''),
					  @점포코드02=isnull(점포코드02,''),
					  @점포코드03=isnull(점포코드03,''),
					  @점포코드04=isnull(점포코드04,''),
					  @점포분류 = 점포분류,
					  @순서3    = 순서3,
					  @점포레벨 = 점포레벨,
					  @직상순서3 = 순서3
				 from 점포마스터_시점별v 
				where 점포코드 =  @직상점포코드 -- 상위코드로... 
				  and @개편년월 between 시작년월 and  종료년월 

                /*
				 if exists(select 'x' FROM  점포마스터_시점별v  WHERE 직상점포코드 = @직상점포코드 and @개편년월 between 시작년월 and  종료년월)

				     SELECT @순서3 = MAX(순서3) FROM  점포마스터_시점별v  WHERE 직상점포코드 = @직상점포코드 and @개편년월 between 시작년월 and  종료년월 

				 else
				     set @순서3 =  @직상순서3
				 */ 
				-- 직상점포의 점포분류체크해서, 아래단계로 넣어주면됨 
				if @점포분류 = '00' begin -- 본사아래로, 사업단이 옮겨감.. 
				    -- set @본부 = @점포코드  -- // 임시로, 채널이 없기 때문에..
					  Raiserror(' 사업단레벨에서 이동은 안됩니다....',16, 1, '', '', '')
				      return
                end

				if @점포분류 = '01' -- 사업단 아래로,, 본부가 이동 
				begin
				   set @본부 = @점포코드
				   --set @순서3 = @순서3+10000000000  -- 11칸.
                end

                if @점포분류 = '02' begin -- 본부 아래로, 지점이 이동.  
				   begin 
				    set @지점 = @점포코드   
					--set @순서3 = @순서3+ 10000000  -- 8칸  
				   end
                end

				if @점포분류 = '04' -- 지점 아래로...센터이 옮겨간다
				  begin 
				   set @센터 = @점포코드
				   --set @순서3 = @순서3 + 100000  -- 6칸
                end 

                if @점포분류 = '05' -- 센터 아래로...팀이 옮겨간다
				  begin 
				   set @팀 = @점포코드
				   --set @순서3 = @순서3 + 100
                  end
				   
				  set @순서3 = @하위_순서3
				 			

            -- insert into 점포변경이력_로그_하위(처리구분,점포코드,직상점포코드,직상레벨, 개편년월,하위순서,변경사원)
			-- select  @GBN,@점포코드,@직상점포코드,@점포분류, @개편년월, @순서3,   @변경사원
			 -- truncate table 점포변경이력_로그_하위
/*
 drop table 점포변경이력_로그_하위
 create table 점포변경이력_로그_하위(
 일련번호        int identity(1,1) ,
 처리구분        varchar(1) null,
 점포코드        varchar(10) null,
 직상점포코드    varchar(10) null,
 직상레벨        varchar(10) null,
 개편년월        varchar(10) null,
 하위순서        numeric(18,0) default 0,
 변경사원        varchar(10),
 작업일자        datetime default getdate()
 )
 */

  --select * from 점포변경이력_로그

			-- set @순서3 = @하위_순서3
   --/////////////////////////////////////////////////////////////////////

 -- else begin
  begin Tran
   
		  -- 조직마스터에 조직정보 변경...
    update a set 
	         회사코드     = @회사코드  ,
	         채널         = @사업단    ,  -- 사업단
			 본부         = @본부      ,  -- 본부
			 사업단       = ''         ,
			 지사         = @지점      ,  -- 지점
			 지점         = @센터      ,  -- 센터
			 팀           = @팀        ,  -- 팀
			 점포코드01   = @점포코드01,
			 점포코드02   = @점포코드02,
			 점포코드03   = @점포코드03,
			 점포코드04   = @점포코드04,
			 직상점포코드 = @직상점포코드,
			 최종개편사유 = @개편사유,
			 최종개편일   = @개편년월,
			 --순서1 = @순서1,
			 순서3 = @순서3
	    from 점포마스터 a
	   where a.점포코드 = @점포코드 
	    
  
  -- /// 조직변경이력 생성
  -- 종료일자 셋팅...
   update a
      set a.종료년월 = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)
     from 점포변경이력 a
    where a.점포코드 = @점포코드
	  and a.종료년월 = ( select max(종료년월) from 점포변경이력 b(nolock)
		                  where b.점포코드 = a.점포코드)

   -- 신규이력 등록... SELECT * FROM 조직변경이력
   insert into 점포변경이력(점포코드, 시작년월,종료년월,개편일자,개편구분,개편사유,
                     회사코드           
				    ,채널          -- 사업단
				    ,본부          -- 본부
				    ,사업단        --
				    ,지사          -- 지점
				    ,지점          -- 센터
				    ,팀            -- 팀
				    ,점포코드01  
				    ,점포코드02  
				    ,점포코드03  
				    ,점포코드04
					,직상점포코드 
					,순서
					,등록사원코드,등록일자,수정사원코드,수정일자 ) 
   select @점포코드,
          @개편년월,  --CONVERT(NVARCHAR(8), getDate(), 112),
		  '999912',
		  CONVERT(NVARCHAR(8), getDate(), 112),'00','조직이동_하위생성', --DT_TO,개편년월,CHANGEGBN,REMARK,
		             '0000000000' 회사코드         
		            ,@사업단
		            ,@본부
		            ,''    
		            ,@지점 
		            ,@센터
		            ,@팀
		            ,@점포코드01
		            ,@점포코드02
		            ,@점포코드03
		            ,@점포코드04
					,@직상점포코드		
					,@순서3  
		            ,@변경사원,getdate()--@DT_REGIST,
		            ,@변경사원,getdate() --@DT_MODIFY 
  -- //////////////////////////////////////////////////////////////////////////////////////////////////////////////////
  


  -- 조직에 딸린 사원 조직변경이력 생성..
  if exists ( select 'x' from 사원점포변경이력 a where a.직상점포코드 = @점포코드 and 종료년월 ='99991231' )
     begin 
		  
		  select 사원코드, 일련번호, isnull(회사코드,'0000000000') 회사코드 
		        , @사업단 as 사업단
		        , @본부   as 본부
				, @지점   as 지점
				, @센터   as 센터
				, @팀     as 팀
				, 직상점포코드, 직급코드, 직책코드, 직책위임월 
				, 시작년월 
		    into #tmp_person 
		    from 사원점포변경이력 a	    
		   where a.직상점포코드 =  @점포코드
			 and a.종료년월 = ( select max(종료년월) from 사원점포변경이력 b
								  where b.사원코드 = a.사원코드
							  ) 
		   
		 --1.사원마스터 변경..
		 update a 
		    set 직상점포   = b.직상점포코드,
			    점포코드   = b.지점        ,
			    회사코드   = b.회사코드    , 
				채널       = b.사업단      ,
			    본부       = b.본부        ,  
			    지사       = b.지점        ,
				지점       = b.센터        ,
			    팀         = b.팀         
		   from 사원마스터$$ a, #tmp_person b 
		   where a.사원코드 = b.사원코드

          -- 2. 조직변경이력 생성
		   update a
		      set a.종료년월 = case when left(b.시작년월,6) = @개편년월
			                        then b.시작년월   -- 같은월이면...
									else convert(char(8),DATEADD(day,-1,@DT_FROM2),112) end
		     from 사원점포변경이력 a, #tmp_person b
		    where a.사원코드 = b.사원코드
			  and a.종료년월 = ( select max(종료년월) from 사원점포변경이력 b
								  where b.사원코드 = a.사원코드)
								     
		   insert 사원점포변경이력
				  (사원코드, 시작년월,종료년월,변경일자,변경구분,변경사유 
				    ,회사코드 
					,채널   -- 사업단
				    ,본부   -- 본부
					,지사   -- 지점
				    ,지점   -- 센터
				    ,팀     -- 팀 			    
					,직상점포코드 
					,직급코드  
				    ,직책코드 
					,직책위임월  
					,등록사원코드,등록일자,수정사원코드,수정일자  )
		   select   b.사원코드,
				    --@개편년월,  --CONVERT(NVARCHAR(8), getDate(), 112),
					case when left(시작년월,6) = @개편년월 then convert(char(8),DATEADD(day,+1,시작년월),112)
					     else @DT_FROM2 end,
				    '99991231',
				     CONVERT(NVARCHAR(8), getDate(), 112),'00','조직이동_하위생성' --@개편사유, --DT_TO,개편년월,CHANGEGBN,REMARK,
				    ,b.회사코드   
					,b.사업단 
				    ,b.본부       
				    ,b.지점 
					,b.센터 
				    ,b.팀  
					,b.직상점포코드 
					,b.직급코드
					,b.직책코드
					,b.직책위임월  
				    ,@변경사원,getdate() 
				    ,@변경사원,getdate()  
			 from   #tmp_person b  

			 -- E: 조직이동 ,  --------------------------------
			  INSERT INTO SY_사원정보변경이력
                (  주민번호                 -- NO_RES
                ,  변경구분코드             -- GB_HISTORY

                ,  변경전_사원코드          -- BF_NO_EMP
                ,  변경전_사원명            -- BF_NM_KORNAME

                ,  변경전_본부 
				,  변경전_지사              --  
                ,  변경전_지점              -- BF_CD_BRANCH
                ,  변경전_팀                -- BF_CD_TEAM
				,  변경전_본부명 
				,  변경전_지사명              --  
                ,  변경전_지점명              -- BF_CD_BRANCH
                ,  변경전_팀명                -- BF_CD_TEAM


                ,  변경전_직책코드          -- BF_CD_JOBRES
                ,  변경전_권한그룹          -- BF_CD_AUTORITY
                
				,  변경일자_구분코드관련일  -- HISTORY_DATE

                ,  변경후_사원코드          -- AF_NO_EMP
                ,  변경후_사원명            -- AF_NM_KORNAME

				,  변경후_본부 
                ,  변경후_지사               --  
                ,  변경후_지점              -- AF_CD_BRANCH
                ,  변경후_팀                --  AF_CD_TEAM
				,  변경후_본부명 
                ,  변경후_지사명               --  
                ,  변경후_지점명              -- AF_CD_BRANCH
                ,  변경후_팀명                --  AF_CD_TEAM

                ,  변경후_직책코드          -- AF_CD_JOBRES
                ,  변경후_권한그룹          -- AF_CD_AUTORITY
                ,  비고                     -- ETC_MEMO

                ,  등록사원코드             -- NO_REGIST
                ,  등록일자                 -- DT_REGIST
                ,  수정사원코드             -- NO_MODIFY
                ,  수정일자                 -- DT_MODIFY
                )
          select
		          '' 
				, 'E'

				, a.사원코드
				, a.사원명 

				, @변경전_본부 
				, @변경전_지점
				, @변경전_센터
				, @변경전_팀
				, @변경전_본부명 
				, @변경전_지점명
				, @변경전_센터명
				, @변경전_팀명

				, ''
				, '' 
				
				, @변경일자                 -- B => 재입사일, C => 퇴사일, D:팀이동일

				, a.사원코드
				, a.사원명
				 
				, b.본부 
				, b.지점
				, b.센터
				, b.팀
				, '' 
				, ''
				, ''
				, ''

				, ''
				, ''
				, '조직이동_하위생성'
				, @변경사원
				, getdate()
				, @변경사원
				, getdate()
              from 사원마스터 a, #tmp_person b where a.사원코드 = b.사원코드
			   
                      -------------------------------------------

	 end 
  --//////////////////////////////////////////////////////////////////////////////////////////////////////////////////// 
  if @@ERROR > 0 begin
	 rollback tran
  end
  else begin
	 COMMIT TRAN
  end 

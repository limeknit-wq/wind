/*
 테이블스펙 Layout 설정
 엑셀로 저장할수 있게
 쿼리 돌린후 결과를 .html 로 저장하면됨.
 */
 /*
 -- drop table sy_테이블스펙
 create table sy_테이블스펙(
 업무구분      varchar(500) ,  -- 인사, 계약, 수수료, 게시판, 시스템
 아이디        int,
 테이블명      varchar(255),
 구분          varchar(255),
 비고          varchar(4000),
 순서          int,
 사용여부      varchar(1) null
 )

 select * -- delete
  from sy_테이블스펙
  where 업무구분 ='계약'

  drop table #tmp_테이블스펙2
  create table #tmp_테이블스펙2(
 업무구분      varchar(500) ,  -- 인사, 계약, 수수료, 게시판, 시스템
 아이디        int,
 테이블명      varchar(255),
 구분          varchar(255),
 비고          varchar(4000)
 )

    -- insert into SY_테이블스펙(업무구분, 아이디, 테이블명, 구분, 비고)
	insert into sy_테이블스펙(업무구분, 아이디, 테이블명, 구분, 비고)
    Select '수입수수료' 업무구분,o.object_id 아이디,   o.name 테이블명, 
	       -- o.object_id,  '[' + s.name + '].[' + o.name + ']', 
            case when type = 'V' then 'View' when type = 'U' then 'Table' end 구분,  
            cast(p.value as varchar(4000)) 비고
            from sys.objects o 
               left outer join sys.schemas s on s.schema_id = o.schema_id 
               left outer join sys.extended_properties p on p.major_id = o.object_id and minor_id = 0 and p.name = 'MS_Description' 
            where type in ('U') --, 'V') 
			  and ( o.name like 'Pay_%' or o.name in ('증번관리_NEW') )   --수입수수료결과관련
			  --and o.name like 'SY%' -- like '%수입수수료_수수료항목%'   --- like '사원%'
            order by type, o.object_id,  o.name  


     select *  -- delete
	   from #tmp_테이블스펙2
	  where 테이블명 like '%계약_비례%'

	  
    insert into sy_테이블스펙(업무구분, 아이디, 테이블명, 구분, 비고)
	
     select *  -- delete
	   from #tmp_테이블스펙2

	     select *  -- delete TBL
		     from (
			SELECT 업무구분, 테이블명, 
			  ROW_NUMBER() OVER (PARTITION BY  업무구분,테이블명 
			  ORDER BY 업무구분, 테이블명  ) AS ROWNUM 
				from sy_테이블스펙  
		   ) as TBL where tbl.ROWNUM > 1
 
 */
 --  P_SY_테이블스펙_엑셀자료생성 '인사'
 --  P_SY_테이블스펙_엑셀자료생성 '조직'
 --  P_SY_테이블스펙_엑셀자료생성 '계약'
 --  P_SY_테이블스펙_엑셀자료생성 '수입수수료'
 --  P_SY_테이블스펙_엑셀자료생성 '지급수수료'
 --  P_SY_테이블스펙_엑셀자료생성 '시스템'
CREATE proc [dbo].[P_SY_테이블스펙_엑셀자료생성]
  @업무구분   varchar(100) -- 인사
as

Declare @i Int, @maxi Int
Declare @j Int, @maxj Int
Declare @sr int
Declare @Output varchar(4000)
--Declare @tmpOutput varchar(max)
Declare @SqlVersion varchar(5)
Declare @last varchar(155), @current varchar(255), @typ varchar(255), @description varchar(4000)

create Table #Tables  (id int identity(1, 1), Object_id int, Name varchar(155), Type varchar(20), [description] varchar(4000))
create Table #Columns (id int identity(1,1), Name varchar(155), Type Varchar(155), Nullable varchar(2), [description] varchar(4000))
create Table #Fk(id int identity(1,1), Name varchar(155), col Varchar(155), refObj varchar(155), refCol varchar(155))
create Table #Constraint(id int identity(1,1), Name varchar(155), col Varchar(155), definition varchar(1000))
create Table #Indexes(id int identity(1,1), Name varchar(155), Type Varchar(25), cols varchar(1000))

 If (substring(@@VERSION, 1, 25 ) = 'Microsoft SQL Server 2016')
   set @SqlVersion = '2008'
else if (substring(@@VERSION, 1, 26 ) = 'Microsoft SQL Server  2000')
   set @SqlVersion = '2000'
else 
   set @SqlVersion = '2008'

Print '<html>'
Print '<head>'
Print '<title>::' + DB_name() + '::</title>'
Print '<style>'
    
Print '      body {'
Print '      font-family:verdana;'
Print '      font-size:9pt;'
Print '      }'
      
Print '      td {'
Print '      font-family:verdana;'
Print '      font-size:9pt;'
Print '      }'
      
Print '      th {'
Print '      font-family:verdana;'
Print '      font-size:9pt;'
Print '      background:#d3d3d3;'
Print '      }'
Print '      table'
Print '      {'
Print '      background:#d3d3d3;'
Print '      }'
Print '      tr'
Print '      {'
Print '      background:#ffffff;'
Print '      }'
Print '   </style>'
Print '</head>'
Print '<body>'

set nocount on;

	  --메가 ga : 수입수수료 집계 후 반영되는 결과테이블만 조회토록 수정
	  --해당 로직은 상황에 맞게 수정해야 함(2021.11.11 백성흠 추가)
	  --추가 이유 : 수입수수료 결과테이블만 만들기 위함
	  IF @업무구분 = '수입수수료'
	  BEGIN
	       --1.수입수수료 결과테이블 체크
		   UPDATE A
		      SET A.사용여부 = 'Y'
		     FROM sy_테이블스펙 A
			      INNER JOIN SY_HRCODE B ON LTRIM(RTRIM(A.테이블명)) = 'Pay_'+LTRIM(RTRIM(B.STR_RELATION5))  --실제 사용되는 테이블명
		                     AND B.CL_CODE = 'IS01'
						     AND (B.CD_CODE LIKE 'ISR1%' OR B.CD_CODE LIKE 'ISR2%')
							 AND B.CD_CODE NOT IN ('ISR100','ISR200')
            WHERE A.업무구분 = '수입수수료'

	       --2.수입수수료 결과테이블 체크 : [증번관리_NEW, Pay_증권번호별수수료]
		   UPDATE A
		      SET A.사용여부 = 'Y'
		     FROM sy_테이블스펙 A
            WHERE A.업무구분 = '수입수수료'
		      AND LTRIM(RTRIM(A.테이블명)) IN ('증번관리_NEW','Pay_증권번호별수수료')
	  END


	  --1.대상자료 저장
      insert into #Tables (Object_id, Name, Type, [description])      
	  select 아이디, 테이블명, 구분, 비고
	   from sy_테이블스펙
	  where 업무구분 = @업무구분
	    AND (CASE WHEN @업무구분 <> '수입수수료' THEN '1' ELSE 사용여부 END)
		  = (CASE WHEN @업무구분 <> '수입수수료' THEN '1' ELSE 'Y' END)
	  ORDER BY 순서, 테이블명 



	  /*
      Select o.object_id,   o.name , 
	       -- o.object_id,  '[' + s.name + '].[' + o.name + ']', 
            case when type = 'V' then 'View' when type = 'U' then 'Table' end,  
            cast(p.value as varchar(4000))
            from sys.objects o 
               left outer join sys.schemas s on s.schema_id = o.schema_id 
               left outer join sys.extended_properties p on p.major_id = o.object_id and minor_id = 0 and p.name = 'MS_Description' 
            where type in ('U') --, 'V') 
			  and o.name =  like '사원%'
            order by type, o.object_id,  o.name  
    */
Set @maxi = @@rowcount
set @i = 1

print '<table border="0" cellspacing="0" cellpadding="0" width="550px" align="center"><tr><td colspan="3" style="height:50;font-size:14pt;text-align:center;"><a name="index"></a><b>Index</b></td></tr></table>'
print '<table border="0" cellspacing="1" cellpadding="0" width="550px" align="center"><tr><th>Sr</th><th>Object</th><th>Type</th></tr>' 
While(@i <= @maxi)
begin
   select @Output =  '<tr><td align="center">' + Cast((@i) as varchar) + '</td><td><a href="#' + Type + ':' + name + '">' + name + '</a></td><td>' + Type + '</td></tr>' 
         from #Tables where id = @i
   
   print @Output
   set @i = @i + 1
end
print '</table><br />'

set @i = 1
While(@i <= @maxi)
begin
   --table header
   select @Output =  '<tr><th align="left"><a name="' + Type + ':' + name + '"></a><b>' + Type + ':' + name + '</b></th></tr>',  @description = [description]
         from #Tables where id = @i
   
   print '<br /><br /><br /><table border="0" cellspacing="0" cellpadding="0" width="750px"><tr><td align="right"><a href="#index">Index</a></td></tr>'
   print @Output
   print '</table><br />'
   print '<table border="0" cellspacing="0" cellpadding="0" width="750px"><tr><td><b>Description</b></td></tr><tr><td>' + isnull(@description, '') + '</td></tr></table><br />' 

   --table columns
   truncate table #Columns 
   if @SqlVersion = '2000' 
      begin
      insert into #Columns  (Name, Type, Nullable, [description])
      --FOR 2000
      Select c.name, 
               type_name(xtype) + (
               case when (type_name(xtype) = 'varchar' or type_name(xtype) = 'nvarchar' or type_name(xtype) ='char' or type_name(xtype) ='nchar')
                  then '(' + cast(length as varchar) + ')' 
                when type_name(xtype) = 'decimal'  
                     then '(' + cast(prec as varchar) + ',' + cast(scale as varchar)   + ')' 
               else ''
               end            
               ), 
               case when isnullable = 1 then 'Y' else 'N'  end, 
               cast(p.value as varchar(8000))
            from syscolumns c
               inner join #Tables t on t.object_id = c.id
               left outer join sysproperties p on p.id = c.id and p.smallid = c.colid and p.name = 'MS_Description' 
            where t.id = @i
            order by c.colorder
      end
   else if @SqlVersion = '2008' 
      begin
      insert into #Columns  (Name, Type, Nullable, [description])
      --FOR 2008   
      Select c.name, 
               type_name(user_type_id) + (
               case when (type_name(user_type_id) = 'varchar' or type_name(user_type_id) = 'nvarchar' or type_name(user_type_id) ='char' or type_name(user_type_id) ='nchar')
                  then '(' + cast(max_length as varchar) + ')' 
                when type_name(user_type_id) in ('decimal','numeric')  
                     then '(' + cast([precision] as varchar) + ',' + cast(scale as varchar)   + ')' 
               else ''
               end            
               ), 
               case when is_nullable = 1 then 'Y' else 'N'  end,
               cast(p.value as varchar(4000))
      from sys.columns c
            inner join #Tables t on t.object_id = c.object_id
            left outer join sys.extended_properties p on p.major_id = c.object_id and p.minor_id  = c.column_id and p.name = 'MS_Description' 
      where t.id = @i
      order by c.column_id
      end
   Set @maxj =   @@rowcount
   set @j = 1

   print '<table border="0" cellspacing="0" cellpadding="0" width="750px"><tr><td><b>Table Columns</b></td></tr></table>' 
   print '<table border="0" cellspacing="1" cellpadding="0" width="750px"><tr><th>Sr.</th><th>Name</th><th>Datatype</th><th>Nullable</th><th>Description</th></tr>' 
   
   While(@j <= @maxj)
   begin
      select @Output = '<tr><td width="20px" align="center">' + Cast((@j) as varchar) + '</td><td width="150px">' + isnull(name,'')  + '</td><td width="150px">' +  upper(isnull(Type,'')) + '</td><td width="50px" align="center">' + isnull(Nullable,'N') + '</td><td>' + isnull([description],'') + '</td></tr>' 
         from #Columns  where id = @j
      
      print    @Output    
      Set @j = @j + 1;
   end

   print '</table><br />'

   --reference key
   truncate table #FK
   if @SqlVersion = '2000' 
      begin
      insert into #FK  (Name, col, refObj, refCol)
   --      FOR 2000
      select object_name(constid), s.name,  object_name(rkeyid) ,  s1.name  
            from sysforeignkeys f
               inner join sysobjects o on o.id = f.constid
               inner join syscolumns s on s.id = f.fkeyid and s.colorder = f.fkey
               inner join syscolumns s1 on s1.id = f.rkeyid and s1.colorder = f.rkey
               inner join #Tables t on t.object_id = f.fkeyid
            where t.id = @i
            order by 1
      end   
   else if @SqlVersion = '2008' 
      begin
      insert into #FK  (Name, col, refObj, refCol)
--      FOR 2008
      select f.name, COL_NAME (fc.parent_object_id, fc.parent_column_id) , object_name(fc.referenced_object_id) , COL_NAME (fc.referenced_object_id, fc.referenced_column_id)     
      from sys.foreign_keys f
         inner  join  sys.foreign_key_columns  fc  on f.object_id = fc.constraint_object_id   
         inner join #Tables t on t.object_id = f.parent_object_id
      where t.id = @i
      order by f.name
      end
   
   Set @maxj =   @@rowcount
   set @j = 1
   if (@maxj >0)
   begin

      print '<table border="0" cellspacing="0" cellpadding="0" width="750px"><tr><td><b>Refrence Keys</b></td></tr></table>' 
      print '<table border="0" cellspacing="1" cellpadding="0" width="750px"><tr><th>Sr.</th><th>Name</th><th>Column</th><th>Reference To</th></tr>' 

      While(@j <= @maxj)
      begin

         select @Output = '<tr><td width="20px" align="center">' + Cast((@j) as varchar) + '</td><td width="150px">' + isnull(name,'')  + '</td><td width="150px">' +  isnull(col,'') + '</td><td>[' + isnull(refObj,'N') + '].[' +  isnull(refCol,'N') + ']</td></tr>' 
            from #FK  where id = @j

         print @Output
         Set @j = @j + 1;
      end

      print '</table><br />'
   end

   --Default Constraints 
   truncate table #Constraint
   if @SqlVersion = '2000' 
      begin
      insert into #Constraint  (Name, col, definition)
      select object_name(c.constid), col_name(c.id, c.colid), s.text
            from sysconstraints c
               inner join #Tables t on t.object_id = c.id
               left outer join syscomments s on s.id = c.constid
            where t.id = @i 
            and 
            convert(varchar,+ (c.status & 1)/1)
            + convert(varchar,(c.status & 2)/2)
            + convert(varchar,(c.status & 4)/4)
            + convert(varchar,(c.status & 8)/8)
            + convert(varchar,(c.status & 16)/16)
            + convert(varchar,(c.status & 32)/32)
            + convert(varchar,(c.status & 64)/64)
            + convert(varchar,(c.status & 128)/128) = '10101000'
      end
   else if @SqlVersion = '2008' 
      begin
      insert into #Constraint  (Name, col, definition)
      select c.name,  col_name(parent_object_id, parent_column_id), c.definition 
      from sys.default_constraints c
         inner join #Tables t on t.object_id = c.parent_object_id
      where t.id = @i
      order by c.name
      end
   Set @maxj =   @@rowcount
   set @j = 1
   if (@maxj >0)
   begin

      print '<table border="0" cellspacing="0" cellpadding="0" width="750px"><tr><td><b>Default Constraints</b></td></tr></table>' 
      print '<table border="0" cellspacing="1" cellpadding="0" width="750px"><tr><th>Sr.</th><th>Name</th><th>Column</th><th>Value</th></tr>' 

      While(@j <= @maxj)
      begin

         select @Output = '<tr><td width="20px" align="center">' + Cast((@j) as varchar) + '</td><td width="250px">' + isnull(name,'')  + '</td><td width="150px">' +  isnull(col,'') + '</td><td>' +  isnull(definition,'') + '</td></tr>' 
            from #Constraint  where id = @j

         print @Output
         Set @j = @j + 1;
      end

   print '</table><br />'
   end


   --Check  Constraints
   truncate table #Constraint
   if @SqlVersion = '2000' 
      begin
      insert into #Constraint  (Name, col, definition)
         select object_name(c.constid), col_name(c.id, c.colid), s.text
            from sysconstraints c
               inner join #Tables t on t.object_id = c.id
               left outer join syscomments s on s.id = c.constid
            where t.id = @i 
            and ( convert(varchar,+ (c.status & 1)/1)
               + convert(varchar,(c.status & 2)/2)
               + convert(varchar,(c.status & 4)/4)
               + convert(varchar,(c.status & 8)/8)
               + convert(varchar,(c.status & 16)/16)
               + convert(varchar,(c.status & 32)/32)
               + convert(varchar,(c.status & 64)/64)
               + convert(varchar,(c.status & 128)/128) = '00101000' 
            or convert(varchar,+ (c.status & 1)/1)
               + convert(varchar,(c.status & 2)/2)
               + convert(varchar,(c.status & 4)/4)
               + convert(varchar,(c.status & 8)/8)
               + convert(varchar,(c.status & 16)/16)
               + convert(varchar,(c.status & 32)/32)
               + convert(varchar,(c.status & 64)/64)
               + convert(varchar,(c.status & 128)/128) = '00100100')

      end
   else if @SqlVersion = '2008' 
      begin
      insert into #Constraint  (Name, col, definition)
         select c.name,  col_name(parent_object_id, parent_column_id), definition 
         from sys.check_constraints c
            inner join #Tables t on t.object_id = c.parent_object_id
         where t.id = @i
         order by c.name
      end
   Set @maxj =   @@rowcount
   
   set @j = 1
   if (@maxj >0)
   begin

      print '<table border="0" cellspacing="0" cellpadding="0" width="750px"><tr><td><b>Check  Constraints</b></td></tr></table>' 
      print '<table border="0" cellspacing="1" cellpadding="0" width="750px"><tr><th>Sr.</th><th>Name</th><th>Column</th><th>Definition</th></tr>' 

      While(@j <= @maxj)
      begin

         select @Output = '<tr><td width="20px" align="center">' + Cast((@j) as varchar) + '</td><td width="250px">' + isnull(name,'')  + '</td><td width="150px">' +  isnull(col,'') + '</td><td>' +  isnull(definition,'') + '</td></tr>' 
            from #Constraint  where id = @j
         print @Output 
         Set @j = @j + 1;
      end

      print '</table><br />'
   end


   --Triggers 
   truncate table #Constraint
   if @SqlVersion = '2000' 
      begin
      insert into #Constraint  (Name)
         select tr.name
         FROM sysobjects tr
            inner join #Tables t on t.object_id = tr.parent_obj
         where t.id = @i and tr.type = 'TR'
         order by tr.name
      end
   else if @SqlVersion = '2008' 
      begin
      insert into #Constraint  (Name)
         SELECT tr.name
         FROM sys.triggers tr
            inner join #Tables t on t.object_id = tr.parent_id
         where t.id = @i
         order by tr.name
      end
   Set @maxj =   @@rowcount
   
   set @j = 1
   if (@maxj >0)
   begin

      print '<table border="0" cellspacing="0" cellpadding="0" width="750px"><tr><td><b>Triggers</b></td></tr></table>' 
      print '<table border="0" cellspacing="1" cellpadding="0" width="750px"><tr><th>Sr.</th><th>Name</th><th>Description</th></tr>' 

      While(@j <= @maxj)
      begin
         select @Output = '<tr><td width="20px" align="center">' + Cast((@j) as varchar) + '</td><td width="150px">' + isnull(name,'')  + '</td><td></td></tr>' 
            from #Constraint  where id = @j
         print @Output 
         Set @j = @j + 1;
      end

      print '</table><br />'
   end

   --Indexes 
   truncate table #Indexes
   if @SqlVersion = '2000' 
      begin
      insert into #Indexes  (Name, type, cols)
         select i.name, case when i.indid = 0 then 'Heap' when i.indid = 1 then 'Clustered' else 'Nonclustered' end , c.name 
         from sysindexes i
            inner join sysindexkeys k  on k.indid = i.indid  and k.id = i.id
            inner join syscolumns c on c.id = k.id and c.colorder = k.colid
            inner join #Tables t on t.object_id = i.id
         where t.id = @i and i.name not like '_WA%'
         order by i.name, i.keycnt
      end
   else if @SqlVersion = '2008' 
      begin
      insert into #Indexes  (Name, type, cols)
         select i.name, case when i.type = 0 then 'Heap' when i.type = 1 then 'Clustered' else 'Nonclustered' end,  col_name(i.object_id, c.column_id)
            from sys.indexes i 
               inner join sys.index_columns c on i.index_id = c.index_id and c.object_id = i.object_id 
               inner join #Tables t on t.object_id = i.object_id
            where t.id = @i
            order by i.name, c.column_id
      end

   Set @maxj =   @@rowcount
   
   set @j = 1
   set @sr = 1
   if (@maxj >0)
   begin

      print '<table border="0" cellspacing="0" cellpadding="0" width="750px"><tr><td><b>Indexes</b></td></tr></table>' 
      print '<table border="0" cellspacing="1" cellpadding="0" width="750px"><tr><th>Sr.</th><th>Name</th><th>Type</th><th>Columns</th></tr>' 
      set @Output = ''
      set @last = ''
      set @current = ''
      While(@j <= @maxj)
      begin
         select @current = isnull(name,'') from #Indexes  where id = @j
                
         if @last <> @current  and @last <> ''
            begin   
            print '<tr><td width="20px" align="center">' + Cast((@sr) as varchar) + '</td><td width="150px">' + @last + '</td><td width="150px">' + @typ + '</td><td>' + @Output  + '</td></tr>' 
            set @Output  = ''
            set @sr = @sr + 1
            end
         
            
         select @Output = @Output + cols + '<br />' , @typ = type
               from #Indexes  where id = @j
         
         set @last = @current    
         Set @j = @j + 1;
      end
      if @Output <> ''
            begin   
            print '<tr><td width="20px" align="center">' + Cast((@sr) as varchar) + '</td><td width="150px">' + @last + '</td><td width="150px">' + @typ + '</td><td>' + @Output  + '</td></tr>' 
            end

      print '</table><br />'
   end

    Set @i = @i + 1;
   Print @Output 
end


Print '</body>'
Print '</html>'

drop table #Tables
drop table #Columns
drop table #FK
drop table #Constraint
drop table #Indexes 
set nocount off


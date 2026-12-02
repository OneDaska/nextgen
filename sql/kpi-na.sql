CREATE OR REPLACE FUNCTION public.nextgen_launch_save_actual(p_kpi text, p_month text, p_actual numeric, p_note text, p_version integer)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
 SET lock_timeout TO '3s'
AS $function$
DECLARE w public.dashboard_workspaces; k jsonb; f text; changed jsonb;
BEGIN
 IF NOT nextgen_access_private.security_ready() THEN RAISE EXCEPTION 'Password change required' USING ERRCODE='42501'; END IF;
 IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Sign in required' USING ERRCODE='42501'; END IF;
 SELECT function_name INTO f FROM public.nextgen_function_access WHERE user_id=auth.uid() AND access_role='contributor';
 IF f IS NULL THEN RAISE EXCEPTION 'Assigned contributor required' USING ERRCODE='42501'; END IF;
 SELECT * INTO STRICT w FROM public.dashboard_workspaces WHERE id=1 FOR UPDATE NOWAIT;
 SELECT value INTO k FROM jsonb_array_elements(w.state->'kpis') WHERE value->>'id'=p_kpi AND value->>'team'=f;
 IF k IS NULL THEN RAISE EXCEPTION 'Function access denied' USING ERRCODE='42501'; END IF;
 IF p_version IS NULL OR p_version<>w.version THEN RAISE EXCEPTION 'Another user saved changes. Refresh before saving again.' USING ERRCODE='40001'; END IF;
 IF p_month IS NULL OR p_month !~ '^20[0-9]{2}-(0[1-9]|1[0-2])$' OR p_note IS NULL OR length(p_note)>10000 OR (p_actual IS NOT NULL AND (p_actual::text IN ('NaN','Infinity','-Infinity') OR p_actual<0 OR p_actual>1e15)) THEN RAISE EXCEPTION 'Invalid KPI entry'; END IF;
 IF k->>'unit'='unconfigured' OR k->'target' IS NULL OR k->'target'='null' THEN RAISE EXCEPTION 'Scoring setup required'; END IF;
 changed:=jsonb_set(w.state,ARRAY['actuals'],coalesce(w.state->'actuals','{}'),true);
 changed:=jsonb_set(changed,ARRAY['actuals',p_month],coalesce(changed#>ARRAY['actuals',p_month],'{}') || jsonb_build_object(p_kpi,coalesce(changed#>ARRAY['actuals',p_month,p_kpi],'{}') || jsonb_build_object('actual',p_actual,'na',false,'note',p_note,'updated',now())),true);
 UPDATE public.dashboard_workspaces SET state=changed,version=w.version+1 WHERE id=1;
 RETURN w.version+1;
END $function$;

CREATE OR REPLACE FUNCTION public.nextgen_launch_save_na(p_kpi text, p_month text, p_note text, p_version integer)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
 SET lock_timeout TO '3s'
AS $function$
DECLARE w public.dashboard_workspaces; k jsonb; f text; changed jsonb;
BEGIN
 IF NOT nextgen_access_private.security_ready() THEN RAISE EXCEPTION 'Password change required' USING ERRCODE='42501'; END IF;
 IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Sign in required' USING ERRCODE='42501'; END IF;
 SELECT function_name INTO f FROM public.nextgen_function_access WHERE user_id=auth.uid() AND access_role='contributor';
 IF f IS NULL THEN RAISE EXCEPTION 'Assigned contributor required' USING ERRCODE='42501'; END IF;
 SELECT * INTO STRICT w FROM public.dashboard_workspaces WHERE id=1 FOR UPDATE NOWAIT;
 SELECT value INTO k FROM jsonb_array_elements(w.state->'kpis') WHERE value->>'id'=p_kpi AND value->>'team'=f;
 IF k IS NULL OR coalesce((k->>'archived')::boolean,false) THEN RAISE EXCEPTION 'Function access denied' USING ERRCODE='42501'; END IF;
 IF p_version IS NULL OR p_version<>w.version THEN RAISE EXCEPTION 'Another user saved changes. Refresh before saving again.' USING ERRCODE='40001'; END IF;
 IF p_month IS NULL OR p_month !~ '^20[0-9]{2}-(0[1-9]|1[0-2])$' OR p_note IS NULL OR length(p_note)>10000 OR length(regexp_replace(p_note,'[[:space:]]','','g'))=0 THEN RAISE EXCEPTION 'Invalid KPI entry'; END IF;

 changed:=jsonb_set(w.state,ARRAY['actuals'],coalesce(w.state->'actuals','{}'),true);
 changed:=jsonb_set(changed,ARRAY['actuals',p_month],coalesce(changed#>ARRAY['actuals',p_month],'{}') || jsonb_build_object(p_kpi,coalesce(changed#>ARRAY['actuals',p_month,p_kpi],'{}') || jsonb_build_object('actual',null,'na',true,'note',btrim(p_note),'updated',now())),true);
 UPDATE public.dashboard_workspaces SET state=changed,version=w.version+1 WHERE id=1;
 RETURN w.version+1;
END $function$;

revoke all on function public.nextgen_launch_save_na(text,text,text,integer) from public, anon;
grant execute on function public.nextgen_launch_save_na(text,text,text,integer) to authenticated;

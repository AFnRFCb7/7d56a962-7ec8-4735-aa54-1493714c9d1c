
{
    inputs = { } ;
    outputs =
        { self } :
            {
                lib =
                    let
                        check =
                            { config , lib , pkgs , ... } :
                                {
                                    config.output =
                                        pkgs.testers.runNixOSTest
                                            {
                                                name = "check" ;
                                                nodes.local =
                                                    { ... } :
                                                        {
                                                            config.environment.systemPackages =
                                                                [
                                                                    (
                                                                        let
                                                                            directory = "/build/failure/check/${ producer }" ;
                                                                            in
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "execute" ;
                                                                                        runtimeEnv =
                                                                                            {
                                                                                                ARGUMENTS_JSON_FILE = builtins.toFile "arguments.json" ( builtins.toJSON config.inputs.arguments ) ;
                                                                                                DIRECTORY = directory ;
                                                                                                FAILURE = builtins.toString 246 ;
                                                                                                HAS_STANDARD_INPUT = if config.inputs.standard-input == null then "false" else "true" ;
                                                                                                STANDARD_INPUT_FILE = if config.inputs.standard-input == null then "" else builtins.toFile "standard-input" config.inputs.standard-input ;
                                                                                            } ;
                                                                                        runtimeInputs =
                                                                                            [
                                                                                                pkgs.coreutils
                                                                                                pkgs.jq
                                                                                                (
                                                                                                    let
                                                                                                        eval =
                                                                                                            lib.evalModules
                                                                                                                {
                                                                                                                    specialArgs = { inherit pkgs ; } ;
                                                                                                                    modules =
                                                                                                                        [
                                                                                                                            checker
                                                                                                                            (
                                                                                                                                { ... } :
                                                                                                                                    {
                                                                                                                                        config.inputs.check =
                                                                                                                                            {
                                                                                                                                                directory = directory ;
                                                                                                                                                invocations =
                                                                                                                                                    [
                                                                                                                                                        {
                                                                                                                                                            arguments = config.inputs.arguments ;
                                                                                                                                                            standard-error = config.inputs.standard-error ;
                                                                                                                                                            standard-input = config.inputs.standard-input ;
                                                                                                                                                        }
                                                                                                                                                    ] ;
                                                                                                                                            } ;
                                                                                                                                    }
                                                                                                                            )
                                                                                                                        ] ;
                                                                                                                } ;
                                                                                                    in eval.config.output
                                                                                                )
                                                                                            ] ;
                                                                                        text =
                                                                                            ''
                                                                                                readonly ARGUMENTS_JSON_FILE DIRECTORY FAILURE HAS_STANDARD_INPUT STANDARD_INPUT_FILE
                                                                                                mapfile -t ARGUMENTS < <( jq --raw-output '.[]' < "$ARGUMENTS_JSON_FILE" )
                                                                                                readonly ARGUMENTS
                                                                                                if [[ "$HAS_STANDARD_INPUT" == true ]]
                                                                                                then
                                                                                                    if failure "${ "$" }{ARGUMENTS[@]}" < "$STANDARD_INPUT_FILE"
                                                                                                    then
                                                                                                        jq --null-input --arg STAGE no-failure-standard-input '{ "stage" : $STAGE }' >&2
                                                                                                        exit "$FAILURE"
                                                                                                    fi
                                                                                                else
                                                                                                    if failure "${ "$" }{ARGUMENTS[@]}"
                                                                                                    then
                                                                                                        jq --null-input '.' >&2
                                                                                                        exit "$FAILURE"
                                                                                                    fi
                                                                                                fi
                                                                                                DIAGNOSTIC_FILES=()
                                                                                                while IFS= read -r FILE
                                                                                                do
                                                                                                    DIAGNOSTIC_FILES+=( "$FILE" )
                                                                                                done < <( find "$DIRECTORY/unique" -mindepth 2 -maxdepth 2 -type f -name flag.jsonl )
                                                                                                if (( ${ "$" }{#DIAGNOSTIC_FILES[@]} > 0 ))
                                                                                                then
                                                                                                    jq --slurp '.' "${ "$" }{DIAGNOSTIC_FILES[@]}" >&2
                                                                                                    exit "$FAILURE"
                                                                                                fi
                                                                                            '' ;
                                                                                    }
                                                                    )
                                                                ] ;
                                                        } ;
                                                testScript =
                                                    ''
                                                        local.wait_for_unit("multi-user.target")
                                                        ${ if config.inputs.mode == true then ''local.succeed("execute")'' else if config.inputs.mode == false then ''local.fail("execute")'' else "" }
                                                    '' ;
                                            } ;
                                    key = builtins.hashString "sha512" ( builtins.concatStringsSep "-" [ producer "check" ] ) ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    arguments = lib.mkOption { type = lib.types.listOf lib.types.str ; } ;
                                                    mode = lib.mkOption { default = true ; type = lib.types.nullOr lib.types.bool ; } ;
                                                    standard-error =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    lib.types.addCheck
                                                                    lib.types.anything
                                                                    (
                                                                        standard-error :
                                                                            let
                                                                                eval = builtins.tryEval ( builtins.deepSeq ( builtins.toJSON standard-error ) true ) ;
                                                                                in eval.success
                                                                    ) ;
                                                            } ;
                                                    standard-input = lib.mkOption { type = lib.types.nullOr lib.types.str ; } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        checker =
                            { config , lib , pkgs , ... } :
                                {
                                    config.output =
                                        let
                                            eval =
                                                lib.evalModules
                                                    {
                                                        specialArgs = { inherit pkgs ; } ;
                                                        modules =
                                                            [
                                                                internal
                                                                (
                                                                    { ... } :
                                                                        {
                                                                            config.inputs =
                                                                                {
                                                                                    check = config.inputs.check ;
                                                                                    errors = config.inputs.errors ;
                                                                                    packages = config.inputs.packages ;
                                                                                } ;
                                                                        }
                                                                )
                                                            ] ;
                                                    } ;
                                            in eval.config.output ;
                                    key = builtins.hashString "sha512" ( builtins.concatStringsSep "-" [ producer "checker" ] ) ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    check =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    lib.types.submodule
                                                                        {
                                                                            options =
                                                                                {
                                                                                    directory = lib.mkOption { default = "/build/checker/failure" ; type = lib.types.str ; } ;
                                                                                    errors =
                                                                                        {
                                                                                            arguments = lib.mkOption { default = 221 ; type = lib.types.ints.between 210 232 ; } ;
                                                                                            expected-standard-error = lib.mkOption { default = 103 ; type = lib.types.ints.between 95 117 ; } ;
                                                                                            expected-status = lib.mkOption { default = 177 ; type = lib.types.ints.between 164 186 ; } ;
                                                                                            invocations = lib.mkOption { default = 241 ; type = lib.types.ints.between 233 255 ; } ;
                                                                                            length = lib.mkOption { default = 83 ; type = lib.types.ints.between 72 94 ; } ;
                                                                                            observed-standard-error = lib.mkOption { default = 17 ; type = lib.types.ints.between 1 25 ; } ;
                                                                                            observed-standard-output = lib.mkOption { default = 39 ; type = lib.types.ints.between 26 48 ; } ;
                                                                                            standard-error = lib.mkOption { default = 198 ; type = lib.types.ints.between 187 209 ; } ;
                                                                                        } ;
                                                                                    invocations =
                                                                                        lib.mkOption
                                                                                            {
                                                                                                type =
                                                                                                    let
                                                                                                        type =
                                                                                                            lib.types.submodule
                                                                                                                {
                                                                                                                    options =
                                                                                                                        {
                                                                                                                            arguments = lib.mkOption { type = lib.types.listOf lib.types.str ; } ;
                                                                                                                            standard-error =
                                                                                                                                lib.mkOption
                                                                                                                                    {
                                                                                                                                        type =
                                                                                                                                            lib.types.addCheck
                                                                                                                                            lib.types.anything
                                                                                                                                            (
                                                                                                                                                standard-error :
                                                                                                                                                    let
                                                                                                                                                        eval = builtins.tryEval ( builtins.deepSeq ( builtins.toJSON standard-error ) true ) ;
                                                                                                                                                        in eval.success
                                                                                                                                            ) ;
                                                                                                                                    } ;
                                                                                                                            standard-input = lib.mkOption { type = lib.types.nullOr lib.types.str ; } ;
                                                                                                                        } ;
                                                                                                                } ;
                                                                                                        in
                                                                                                            lib.types.addCheck
                                                                                                                ( lib.types.listOf type )
                                                                                                                (
                                                                                                                    invocations :
                                                                                                                        builtins.length invocations ==
                                                                                                                            builtins.length
                                                                                                                                (
                                                                                                                                    lib.unique
                                                                                                                                        (
                                                                                                                                            builtins.map
                                                                                                                                                (
                                                                                                                                                    invocation :
                                                                                                                                                        {
                                                                                                                                                            inherit ( invocation ) arguments standard-input ;
                                                                                                                                                        }
                                                                                                                                                )
                                                                                                                                                invocations
                                                                                                                                        )
                                                                                                                                )
                                                                                                                ) ;
                                                                                            } ;
                                                                                    packages =
                                                                                        {
                                                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                                                        } ;
                                                                                } ;
                                                                        } ;
                                                            } ;
                                                    errors =
                                                        {
                                                            planned = lib.mkOption { default = 149 ; type = lib.types.ints.between 141 163 ; } ;
                                                        } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        checks =
                            { lib , pkgs , ... } :
                                {
                                    config.output =
                                        [
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                arguments = [ "2414547739794287" "1471268797685419" ] ;
                                                                                                mode = true ;
                                                                                                standard-error = { arguments = [ "2414547739794287" "1471268797685419" ] ; standard-input = "1944477394464994" ; } ;
                                                                                                standard-input = "1944477394464994" ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        with standard input
                                                    '' ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                arguments = [ "6541338239164389" "6248147861196952" ] ;
                                                                                                mode = true ;
                                                                                                standard-error = { arguments = [ "6541338239164389" "6248147861196952" ] ; } ;
                                                                                                standard-input = null ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        without standard input
                                                    '' ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                arguments = [ "7635925473192647" "1581886561782891" ] ;
                                                                                                mode = false ;
                                                                                                standard-error = { arguments = [ "5216284846931137" "7223376629928364" ] ; } ;
                                                                                                standard-input = "8622447986992929" ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        Verify that execution fails when the observed arguments,
                                                        standard-error, and standard-input do not match the expected
                                                        invocation.

                                                        We give the test standard input.
                                                        it expects no standard input.

                                                        Enabling this test enables one to
                                                        1. verify that the checks actually do stuff
                                                        2. see what is supposed to be generated
                                                    '' ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                arguments = [ "6715217338915877" "6625568541898981" ] ;
                                                                                                mode = false ;
                                                                                                standard-error = { arguments = [ "8224687523435132" "6482614695292339" ] ; standard-input = "7983639688771259" ; } ;
                                                                                                standard-input = null ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        Verify that execution fails when the observed arguments,
                                                        standard-error, and standard-input do not match the expected
                                                        invocation.

                                                        We do not give the test standard input.
                                                        it expects standard input.

                                                        Enabling this test enables one to
                                                        1. verify that the checks actually do stuff
                                                        2. see what is supposed to be generated
                                                    '' ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                arguments = [ "3268182464231623" "7235655536541688" ] ;
                                                                                                mode = false ;
                                                                                                standard-error = { arguments = [ "7769365162772387" "1132583834751227" ] ; standard-input = "2437774715659432" ; } ;
                                                                                                standard-input = "5459936714974857" ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        Verify that execution fails when the observed arguments,
                                                        standard-error, and standard-input do not match the expected
                                                        invocation.

                                                        We give the test standard input.
                                                        it expects no standard input.

                                                        Enabling this test enables one to
                                                        1. verify that the checks actually do stuff
                                                        2. see what is supposed to be generated
                                                    '' ;
                                            }
                                        ] ;
                                    key = builtins.hashString "sha512" ( builtins.concatStringsSep "-" [ producer "checks" ] ) ;
                                    options =
                                        {
                                            output =
                                                lib.mkOption
                                                    {
                                                        readOnly = true ;
                                                        type =
                                                            let
                                                                type =
                                                                    lib.types.submodule
                                                                        {
                                                                            options =
                                                                                {
                                                                                    check = lib.mkOption { type = lib.types.package ; } ;
                                                                                    description = lib.mkOption { type = lib.types.str ; } ;
                                                                                } ;
                                                                        } ;
                                                                in lib.types.listOf type ;
                                                    } ;
                                        } ;
                                } ;
                        internal =
                            { config , lib , pkgs , ... } :
                                {
                                    config.output =
                                        let
                                            check =
                                                pkgs.writeShellApplication
                                                    {
                                                        name = "failure" ;
                                                        runtimeEnv =
                                                            {
                                                                ARGUMENTS_EXIT_CODE = builtins.toString config.inputs.check.errors.arguments ;
                                                                DIRECTORY = config.inputs.check.directory ;
                                                                EXPECTED_STANDARD_ERROR_EXIT_CODE = builtins.toString config.inputs.check.errors.expected-standard-error ;
                                                                EXPECTED_STANDARD_OUTPUT = "" ;
                                                                EXPECTED_STATUS_EXIT_CODE = builtins.toString config.inputs.check.errors.expected-status ;
                                                                INVOCATIONS_EXIT_CODE = builtins.toString config.inputs.check.errors.invocations ;
                                                                INVOCATIONS_FILE = builtins.toFile "invocations.json" ( builtins.toJSON ( builtins.map ( invocation :  invocation // { standard-error = invocation.standard-error ; status = config.inputs.errors.planned ; } ) config.inputs.check.invocations ) ) ;
                                                                LENGTH_EXIT_CODE = builtins.toString config.inputs.check.errors.length ;
                                                                OBSERVED_STANDARD_ERROR_EXIT_CODE = builtins.toString config.inputs.check.errors.observed-standard-error ;
                                                                OBSERVED_STANDARD_OUTPUT_EXIT_CODE = builtins.toString config.inputs.check.errors.observed-standard-output ;
                                                                PRODUCER = producer ;
                                                                STANDARD_ERROR_EXIT_CODE = builtins.toString config.inputs.check.errors.standard-error ;
                                                            } ;
                                                        runtimeInputs = [ implementation config.inputs.check.packages.coreutils config.inputs.check.packages.jq ] ;
                                                        text =
                                                            ''
                                                                readonly ARGUMENTS_EXIT_CODE DIRECTORY EXPECTED_STANDARD_ERROR_EXIT_CODE EXPECTED_STANDARD_OUTPUT EXPECTED_STATUS_EXIT_CODE INVOCATIONS_EXIT_CODE INVOCATIONS_FILE LENGTH_EXIT_CODE OBSERVED_STANDARD_ERROR_EXIT_CODE OBSERVED_STANDARD_OUTPUT_EXIT_CODE PRODUCER STANDARD_ERROR_EXIT_CODE
                                                                mkdir --parents "$DIRECTORY/unique"
                                                                INDEX=0
                                                                while ! mkdir "$DIRECTORY/unique/$INDEX" 2> /dev/null
                                                                do
                                                                    INDEX=$(( INDEX + 1 ))
                                                                done
                                                                readonly INDEX
                                                                # shellcheck disable=SC2317
                                                                cleanup ( ) {
                                                                    EXIT_CODE="$?"
                                                                    readonly EXIT_CODE
                                                                    if [[ "$EXIT_CODE" != 0 ]]
                                                                    then
                                                                        jq \
                                                                        --compact-output \
                                                                        --null-input \
                                                                        --sort-keys \
                                                                        --argjson EXIT_CODE "$EXIT_CODE" \
                                                                        --arg INVOCATIONS_FILE "$INVOCATIONS_FILE" \
                                                                        --arg PRODUCER "$PRODUCER" \
                                                                        --arg STAGE new-trap \
                                                                        '{
                                                                            "exit-code" : $EXIT_CODE ,
                                                                            "invocations-file" : $INVOCATIONS_FILE ,
                                                                            "producer" : $PRODUCER ,
                                                                            "stage" : $STAGE
                                                                        }' >> "$DIRECTORY/unique/$INDEX/flag.jsonl"
                                                                    fi
                                                                    if [[ -v OBSERVED_STATUS ]]
                                                                    then
                                                                        exit "$OBSERVED_STATUS"
                                                                    else
                                                                        exit "$EXIT_CODE"
                                                                    fi
                                                                }
                                                                trap cleanup EXIT
                                                                ARGUMENTS_JSON="$( jq --null-input --args --sort-keys '$ARGS.positional' "$@" )" || exit "$ARGUMENTS_EXIT_CODE"
                                                                readonly ARGUMENTS_JSON
                                                                if [[ -t 0 ]]
                                                                then
                                                                    HAS_STANDARD_INPUT=false
                                                                    readonly HAS_STANDARD_INPUT
                                                                    touch "$DIRECTORY/unique/$INDEX/standard-input"
                                                                    if failure "$@" > "$DIRECTORY/unique/$INDEX/standard-output" 2> "$DIRECTORY/unique/$INDEX/standard-error"
                                                                    then
                                                                        OBSERVED_STATUS="$?"
                                                                        readonly OBSERVED_STATUS
                                                                    else
                                                                        OBSERVED_STATUS="$?"
                                                                        readonly OBSERVED_STATUS
                                                                    fi
                                                                else
                                                                    HAS_STANDARD_INPUT=true
                                                                    readonly HAS_STANDARD_INPUT
                                                                    cat > "$DIRECTORY/unique/$INDEX/standard-input"
                                                                    if failure "$@" < "$DIRECTORY/unique/$INDEX/standard-input" > "$DIRECTORY/unique/$INDEX/standard-output" 2> "$DIRECTORY/unique/$INDEX/standard-error"
                                                                    then
                                                                        OBSERVED_STATUS="$?"
                                                                        readonly OBSERVED_STATUS
                                                                    else
                                                                        OBSERVED_STATUS="$?"
                                                                        readonly OBSERVED_STATUS
                                                                    fi
                                                                fi
                                                                INVOCATIONS="$( jq '.' "$INVOCATIONS_FILE" )" || exit "$INVOCATIONS_EXIT_CODE"
                                                                readonly INVOCATIONS
                                                                OBSERVED_STANDARD_ERROR="$( jq '.' "$DIRECTORY/unique/$INDEX/standard-error" )" || exit "$OBSERVED_STANDARD_ERROR_EXIT_CODE"
                                                                readonly OBSERVED_STANDARD_ERROR
                                                                jq \
                                                                    --null-input \
                                                                    --sort-keys \
                                                                    --argjson ARGUMENTS "$ARGUMENTS_JSON" \
                                                                    --argjson HAS_STANDARD_INPUT "$HAS_STANDARD_INPUT" \
                                                                    --argjson INVOCATIONS "$INVOCATIONS" \
                                                                    --rawfile STANDARD_INPUT "$DIRECTORY/unique/$INDEX/standard-input" \
                                                                    '
                                                                        $INVOCATIONS
                                                                        | map(
                                                                            select(
                                                                                .arguments == $ARGUMENTS
                                                                                and .["standard-input"] == (
                                                                                    if $HAS_STANDARD_INPUT then $STANDARD_INPUT else null end
                                                                                )
                                                                            )
                                                                        )
                                                                    ' > "$DIRECTORY/unique/$INDEX/invocations.json"
                                                                if [[ -s "$DIRECTORY/unique/$INDEX/standard-output" ]]
                                                                then
                                                                    OBSERVED_STANDARD_OUTPUT="$( cat "$DIRECTORY/unique/$INDEX/standard-output" )" || exit "$OBSERVED_STANDARD_OUTPUT_EXIT_CODE"
                                                                    readonly OBSERVED_STANDARD_OUTPUT
                                                                    jq \
                                                                        --null-input \
                                                                        --sort-keys \
                                                                        --argjson ARGUMENTS "$ARGUMENTS_JSON" \
                                                                        --arg OBSERVED_STANDARD_OUTPUT "$OBSERVED_STANDARD_OUTPUT" \
                                                                        --argjson OBSERVED_STATUS "$OBSERVED_STATUS" \
                                                                        --arg PRODUCER "$PRODUCER" \
                                                                        --arg STAGE main \
                                                                        --arg "$STANDARD_INPUT" "$STANDARD_INPUT" \
                                                                        '{
                                                                            "arguments" : $ARGUMENTS ,
                                                                            "index" : $INDEX ,
                                                                            "producer" : $PRODUCER ,
                                                                            "stage" : $STAGE ,
                                                                            "standard-input" : ( if $HAS_STANDARD_INPUT then $STANDARD_INPUT else null end ) ,
                                                                            "observed" :
                                                                                {
                                                                                    "standard-output" : $OBSERVED_STANDARD_OUTPUT ,
                                                                                    "status" : $OBSERVED_STATUS
                                                                                }
                                                                        }' >> "$DIRECTORY/unique/$INDEX/flag.jsonl"
                                                                fi
                                                                LENGTH="$( jq --raw-output 'length' "$DIRECTORY/unique/$INDEX/invocations.json" )" || exit "$LENGTH_EXIT_CODE"
                                                                readonly LENGTH
                                                                if [[ "$LENGTH" == 1 ]]
                                                                then
                                                                    EXPECTED_STANDARD_ERROR="$( jq '.[0]["standard-error"]' "$DIRECTORY/unique/$INDEX/invocations.json" )" || exit "$EXPECTED_STANDARD_ERROR_EXIT_CODE"
                                                                    readonly EXPECTED_STANDARD_ERROR
                                                                    EXPECTED_STATUS="$( jq '.[0]["status"]' "$DIRECTORY/unique/$INDEX/invocations.json" )" || exit "$EXPECTED_STATUS_EXIT_CODE"
                                                                    readonly EXPECTED_STATUS
                                                                    if [[ "$EXPECTED_STANDARD_ERROR" != "$OBSERVED_STANDARD_ERROR" ]] || [[ "$EXPECTED_STATUS" != "$OBSERVED_STATUS" ]]
                                                                    then
                                                                        jq \
                                                                            --null-input \
                                                                            --sort-keys \
                                                                            --argjson ARGUMENTS "$ARGUMENTS_JSON" \
                                                                            --argjson EXPECTED_STANDARD_ERROR "$EXPECTED_STANDARD_ERROR" \
                                                                            --argjson EXPECTED_STATUS "$EXPECTED_STATUS" \
                                                                            --argjson HAS_STANDARD_INPUT "$HAS_STANDARD_INPUT" \
                                                                            --argjson INDEX "$INDEX" \
                                                                            --argjson OBSERVED_STANDARD_ERROR "$OBSERVED_STANDARD_ERROR" \
                                                                            --argjson OBSERVED_STATUS "$OBSERVED_STATUS" \
                                                                            --arg PRODUCER "$PRODUCER" \
                                                                            --arg STAGE main \
                                                                            --arg "$STANDARD_INPUT" "$STANDARD_INPUT" \
                                                                            '{
                                                                                "arguments" : $ARGUMENTS ,
                                                                                "has-standard-output" : $HAS_STANDARD_OUTPUT ,
                                                                                "index" : $INDEX ,
                                                                                "producer" : $PRODUCER ,
                                                                                "stage" : $STAGE ,
                                                                                "standard-input" : ( if $HAS_STANDARD_INPUT then $STANDARD_INPUT else null end ) ,
                                                                                "expected" :
                                                                                    {
                                                                                        "standard-error" : $EXPECTED_STANDARD_ERROR ,
                                                                                        "status" : $EXPECTED_STATUS
                                                                                    } ,
                                                                                "observed" :
                                                                                    {
                                                                                        "standard-error" : $OBSERVED_STANDARD_ERROR ,
                                                                                        "status" : $OBSERVED_STATUS
                                                                                    }
                                                                            }' >> "$DIRECTORY/unique/$INDEX/flag.jsonl"
                                                                    fi
                                                                    printf '%s' "$EXPECTED_STANDARD_ERROR" >&2
                                                                    printf '%s' "$EXPECTED_STANDARD_OUTPUT"
                                                                else
                                                                    jq \
                                                                        --null-input \
                                                                        --sort-keys \
                                                                        --argjson ARGUMENTS "$ARGUMENTS_JSON" \
                                                                        --argjson HAS_STANDARD_INPUT "$HAS_STANDARD_INPUT" \
                                                                        --argjson HAS_STANDARD_OUTPUT "$HAS_STANDARD_OUTPUT" \
                                                                        --argjson INDEX "$INDEX" \
                                                                        --argjson INVOCATIONS "$INVOCATIONS" \
                                                                        --argjson OBSERVED_STANDARD_ERROR "$OBSERVED_STANDARD_ERROR" \
                                                                        --argjson OBSERVED_STATUS "$OBSERVED_STATUS" \
                                                                        --arg PRODUCER "$PRODUCER" \
                                                                        --arg STAGE main \
                                                                        --arg "$STANDARD_INPUT" "$STANDARD_INPUT" \
                                                                        '{
                                                                            "arguments" : $ARGUMENTS ,
                                                                            "has-standard-output" : $HAS_STANDARD_OUTPUT ,
                                                                            "index" : $INDEX ,
                                                                            "producer" : $PRODUCER ,
                                                                            "stage" : $STAGE ,
                                                                            "standard-input" : ( if $HAS_STANDARD_INPUT then $STANDARD_INPUT else null end ) ,
                                                                            "invocations" : $INVOCATIONS ,
                                                                            "observed" :
                                                                                {
                                                                                    "standard-error" : $OBSERVED_STANDARD_ERROR ,
                                                                                    "standard-output" : $OBSERVED_STANDARD_OUTPUT ,
                                                                                    "status" : $OBSERVED_STATUS
                                                                                }
                                                                        }' >> "$DIRECTORY/unique/$INDEX/flag.jsonl"
                                                                    printf '%s' "$OBSERVED_STANDARD_ERROR" >&2
                                                                    printf '%s' "$OBSERVED_STANDARD_OUTPUT"
                                                                fi
                                                            '' ;
                                                    } ;
                                            implementation =
                                                pkgs.writeShellApplication
                                                    {
                                                        name = "failure" ;
                                                        runtimeEnv = { PLANNED_EXIT_CODE = builtins.toString config.inputs.errors.planned ; } ;
                                                        runtimeInputs = [ config.inputs.packages.coreutils config.inputs.packages.jq ] ;
                                                        text =
                                                            ''
                                                                readonly PLANNED_EXIT_CODE
                                                                if [[ -t 0 ]]
                                                                then
                                                                    jq --null-input --args --sort-keys '{ "arguments" : $ARGS.positional }' "$@" >&2
                                                                else
                                                                    jq --args --raw-input --slurp --sort-keys '{ "arguments" : $ARGS.positional , "standard-input" : . }' "$@" >&2
                                                                fi
                                                                exit "$PLANNED_EXIT_CODE"
                                                            '' ;
                                                    } ;
                                            in if config.inputs.check == null then implementation else check ;
                                    key = builtins.hashString "sha512" ( builtins.concatStringsSep "-" [ producer "internal" ] ) ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    check =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    let
                                                                        type =
                                                                            lib.types.submodule
                                                                                {
                                                                                    options =
                                                                                        {
                                                                                            directory = lib.mkOption { type = lib.types.str ; } ;
                                                                                            errors =
                                                                                                {
                                                                                                    arguments = lib.mkOption { type = lib.types.ints.between 210 232 ; } ;
                                                                                                    expected-standard-error = lib.mkOption { type = lib.types.ints.between 95 117 ; } ;
                                                                                                    expected-status = lib.mkOption { type = lib.types.ints.between 164 186 ; } ;
                                                                                                    invocations = lib.mkOption { type = lib.types.ints.between 233 255 ; } ;
                                                                                                    length = lib.mkOption { type = lib.types.ints.between 72 94 ; } ;
                                                                                                    observed-standard-error = lib.mkOption { type = lib.types.ints.between 1 25 ; } ;
                                                                                                    observed-standard-output = lib.mkOption { type = lib.types.ints.between 26 48 ; } ;
                                                                                                    standard-error = lib.mkOption { type = lib.types.ints.between 187 209 ; } ;
                                                                                                } ;
                                                                                            invocations =
                                                                                                lib.mkOption
                                                                                                    {
                                                                                                        type =
                                                                                                            let
                                                                                                                type =
                                                                                                                    lib.types.submodule
                                                                                                                        {
                                                                                                                            options =
                                                                                                                                {
                                                                                                                                    arguments = lib.mkOption { type = lib.types.listOf lib.types.str ; } ;
                                                                                                                                    standard-error =
                                                                                                                                        lib.mkOption
                                                                                                                                            {
                                                                                                                                                type =
                                                                                                                                                    lib.types.addCheck
                                                                                                                                                    lib.types.anything
                                                                                                                                                    (
                                                                                                                                                        standard-error :
                                                                                                                                                            let
                                                                                                                                                                eval = builtins.tryEval ( builtins.deepSeq ( builtins.toJSON standard-error ) true ) ;
                                                                                                                                                                in eval.success
                                                                                                                                                    ) ;
                                                                                                                                            } ;
                                                                                                                                    standard-input = lib.mkOption { type = lib.types.nullOr lib.types.str ; } ;
                                                                                                                                } ;
                                                                                                                        } ;
                                                                                                                in
                                                                                                                    lib.types.addCheck
                                                                                                                        ( lib.types.listOf type )
                                                                                                                        (
                                                                                                                            invocations :
                                                                                                                                builtins.length invocations ==
                                                                                                                                    builtins.length
                                                                                                                                        (
                                                                                                                                            lib.unique
                                                                                                                                                (
                                                                                                                                                    builtins.map
                                                                                                                                                        (
                                                                                                                                                            invocation :
                                                                                                                                                                {
                                                                                                                                                                    inherit ( invocation ) arguments standard-input ;
                                                                                                                                                                }
                                                                                                                                                        )
                                                                                                                                                        invocations
                                                                                                                                                )
                                                                                                                                        )
                                                                                                                        ) ;
                                                                                                    } ;
                                                                                            packages =
                                                                                                {
                                                                                                    coreutils = lib.mkOption { type = lib.types.package ; } ;
                                                                                                    jq = lib.mkOption { type = lib.types.package ; } ;
                                                                                                } ;
                                                                                        } ;
                                                                                } ;
                                                                        in lib.types.nullOr type ;
                                                            } ;
                                                    errors =
                                                        {
                                                            planned = lib.mkOption { type = lib.types.ints.between 141 163 ; } ;
                                                        } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { type = lib.types.package ; } ;
                                                            jq = lib.mkOption { type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        user =
                            { config , lib , pkgs , ... } :
                                {
                                    config.output =
                                        let
                                            eval =
                                                lib.evalModules
                                                    {
                                                        specialArgs = { inherit pkgs ; } ;
                                                        modules =
                                                            [
                                                                internal
                                                                (
                                                                    { ... } :
                                                                        {
                                                                            config.inputs =
                                                                                {
                                                                                    check = null ;
                                                                                    errors = config.inputs.errors ;
                                                                                    packages = config.inputs.packages ;
                                                                                } ;
                                                                        }
                                                                )
                                                            ] ;
                                                    } ;
                                            in eval.config.output ;
                                    key = builtins.hashString "sha512" ( builtins.concatStringsSep "-" [ producer "user" ] ) ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    errors.planned = lib.mkOption { default = 158 ; type = lib.types.ints.between 141 163 ; } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        producer = "4282913718834538" ;
                        in { inherit check checker checks user ; } ;
            } ;
}


{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'app.client/main!) (:mode :js) (:reload-fn 'app.client/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |recollect/ |respo-ui.calcit/ |ws-edn.calcit/ |cumulo-util.calcit/ |cumulo-reel.calcit/ |phlox/ |bisection-key/ |pointed-prompt/
      :type-slots $ {}
    :server $ {} (:description |) (:init-fn 'app.server/main!) (:mode :native) (:reload-fn 'app.server/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ [] |recollect/ |ws-edn.calcit/ |cumulo-util.calcit/ |cumulo-reel.calcit/ |calcit-wss/ |calcit.std/ |bisection-key/
      :type-slots $ {}
  :files $ {}
    'app.client $ %{} 'FileEntry
      :defs $ {}
        '*states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *states
            {} $ :states $ {}
              :cursor $ []
          :examples $ []
          :schema $ quote $ Ref (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store None
          :examples $ []
          :schema $ quote $ Ref (Option schema/ClientStore)
        'FontObserverHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait FontObserverHost
            .load! $ Fn app.client/FontObserverHost $ -> js-ffi.shared/PromiseHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :load! |load
          :schema $ quote Trait
        'connect! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect! ()
            let
                location $ browser/location-snapshot
                params $ shared/search-params-create $ :search location
                host $ .unwrap-or (shared/search-params-get params |host) (:hostname location)
                port $ .unwrap-or (shared/search-params-get params |port)
                  str $ :port config/site
                opened $ fn (event) (simulate-login!) &unit
                closed $ fn (event) (reset! *store None) (render-app! false) (shared/console-error! "|Lost connection!") &unit
              ws-edn.client/ws-connect-typed! (str |ws:// host |: port)
                ws-edn.client/ClientConfig :retry-base-ms None :retry-max-ms None :retry-jitter None :heartbeat-timeout-ms None :class-mapper schema/client-wire-classes
                ws-edn.client/ClientCallbacks :on-open (Some opened) :on-close (Some closed) :on-error None :on-data $ Some on-server-data
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            match op
              (:states cursor opt-data)
                match opt-data
                  (:some state)
                    do
                      reset! *states $ update-states @*states cursor state
                      render-app! false
                  (:none) &unit
              (:op tag opt-data)
                match tag
                  :effect/connect $ connect!
                  :user/log-out $ send-op! $ schema/Op :user/log-out
                  :reel/reset $ send-op! $ schema/Op :reel/reset
                  :reel/merge $ send-op! $ schema/Op :reel/merge
                  :effect/persist $ send-op! $ schema/Op :effect/persist
                  :workspace/add-point $ send-op! $ schema/Op :workspace/add-point
                  :session/remove-message $ match opt-data
                    (:some v)
                      match v
                        (String id)
                          send-op! $ schema/Op :session/remove-message id
                        _ $ println "|Rejected :session/remove-message payload"
                    (:none) (println "|Rejected :session/remove-message payload")
                  :user/log-in $ match opt-data
                    (:some v)
                      match v
                        (List xs)
                          if
                            = 2 $ .len xs
                            match
                              .unwrap $ get xs 0
                              (String u)
                                match
                                  .unwrap $ get xs 1
                                  (String p)
                                    send-op! $ schema/Op :user/log-in u p
                                  _ $ println "|Rejected :user/log-in password"
                              _ $ println "|Rejected :user/log-in username"
                            println "|Rejected :user/log-in payload"
                        _ $ println "|Rejected :user/log-in payload"
                    (:none) (println "|Rejected :user/log-in payload")
                  :user/sign-up $ match opt-data
                    (:some v)
                      match v
                        (List xs)
                          if
                            = 2 $ .len xs
                            match
                              .unwrap $ get xs 0
                              (String u)
                                match
                                  .unwrap $ get xs 1
                                  (String p)
                                    send-op! $ schema/Op :user/sign-up u p
                                  _ $ println "|Rejected :user/sign-up password"
                              _ $ println "|Rejected :user/sign-up username"
                            println "|Rejected :user/sign-up payload"
                        _ $ println "|Rejected :user/sign-up payload"
                    (:none) (println "|Rejected :user/sign-up payload")
                  :workspace/update-point $ match opt-data
                    (:some v)
                      match v
                        (List xs)
                          if
                            = 2 $ .len xs
                            match
                              .unwrap $ get xs 0
                              (String k)
                                match
                                  .unwrap $ get xs 1
                                  (List coords)
                                    if
                                      = 2 $ .len coords
                                      match
                                        .unwrap $ get coords 0
                                        (Number x)
                                          match
                                            .unwrap $ get coords 1
                                            (Number y)
                                              send-op! $ schema/Op :workspace/update-point k $ [] x y
                                            _ $ println "|Rejected point y"
                                        _ $ println "|Rejected point x"
                                      println "|Rejected point coords"
                                  _ $ println "|Rejected point coords"
                              _ $ println "|Rejected point key"
                            println "|Rejected :workspace/update-point payload"
                        _ $ println "|Rejected :workspace/update-point payload"
                    (:none) (println "|Rejected :workspace/update-point payload")
                  _ $ println "|Unknown UI op:" tag
            , &unit
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxOp (-> Unit) (:features :io :js-ffi :state)
        'load-fonts! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn load-fonts! (ready)
            let
                host $ unsafe-coerce
                  js/Promise.all $ calcit.js/js-array
                    .load! $ unsafe-coerce (calcit.js/new FontFaceObserver "|Josefin Sans") FontObserverHost
                    .load! $ unsafe-coerce (calcit.js/new FontFaceObserver |Hind) FontObserverHost
                  , 'js-ffi.shared/PromiseHost
              host .then! $ fn (_)
                fn-type $ Fn (JsNullish JsObject) (-> Unit)
                ready
                , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            Fn $ -> Unit
            -> Unit
            :features :js-ffi
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            load-fonts! $ fn ()
              fn-type $ Fn $ -> Unit
              render-app! false
            connect!
            on-page-touch $ fn ()
              fn-type $ Fn $ -> Unit
              when (.none? @*store) (connect!)
              , &unit
            println "|App started!"
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'on-server-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-server-data (data)
            match (schema/decode-server-packet data)
              (:err detail) (println "|Rejected server packet:" detail)
              (:ok packet)
                match packet $
                  :patch changes
                  match (schema/apply-store-patch @*store changes)
                    (:ok store)
                      do
                        reset! *store $ Some store
                        render-app! false
                    (:err detail) (println "|Rejected store patch:" detail)
            , &unit
          :examples $ []
          :schema $ quote $ Fn Input (-> Unit) (:generics Input) (:features :io :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (render-app! true) (println "|Code updated.") &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! (swap?)
            let
                states-map $ match (get @*states :states)
                  (:some v)
                    match v
                      (Map m) m
                      _ $ assert-type ({}) (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
                  (:none)
                    assert-type ({}) (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
              render! (comp-container states-map @*store) dispatch! $ {} $ :swap? swap?
            , &unit
          :examples $ []
          :schema $ quote $ Fn Bool (-> Unit) (:features :io :state)
        'send-op! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn send-op! (op)
            ws-send! $ schema/op-wire op
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :state)
        'simulate-login! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn simulate-login! ()
            match
              browser/storage-get $ :storage-key config/site
              (:none) (println "|Found no storage.")
              (:some text)
                match
                  try-parse-cirru-edn-as text $ Tuple String String
                  (:ok pair)
                    let[] (username password) pair $ send-op! $ schema/Op :user/log-in username password
                  (:err detail) (println "|Rejected stored credentials:" detail)
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.client
          :require
            phlox.core :refer $ render!
            |fontfaceobserver-es :default FontFaceObserver
            phlox.cursor :refer $ update-states
            app.comp.container :refer $ comp-container
            app.config :as config
            ws-edn.client :refer $ ws-connect! ws-send!
            cumulo-util.core :refer $ on-page-touch
            app.schema :as schema
            js-ffi.browser :as browser
            js-ffi.shared :as shared
    'app.comp.container $ %{} 'FileEntry
      :defs $ {} $ 'comp-container
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (states store)
            let
                content $ match store
                  (:none)
                    text $ {} (:text "|Client is offline...")
                      :position $ [] -80 -40
                      :style $ {} (:font-family ui/font-fancy)
                        :fill $ hslx 0 0 50
                        :font-size 40
                        :font-weight 300
                  (:some store)
                    let
                        messages $ :messages $ :session store
                      container ({})
                        if (:logged-in? store)
                          container ({})
                            comp-workspace (>> states :workspace) (:points store)
                          comp-signin $ >> states :signin
                        match (:user store)
                          (:some user) (comp-profile user)
                          (:none)
                            container $ {}
                        comp-messages $ {}
                          :messages $ -> messages (.keys) (.to-list)
                            .map $ fn (key)
                              fn-type $ Fn String $ -> (Map Tag String)
                              let
                                  message $ .unwrap $ .get messages key
                                {}
                                  :id $ :id message
                                  :text $ :text message
                          :position $ [] 200 -200
                          :on-pointertap $ fn (message d!)
                            fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                            match message
                              (Map m)
                                match (get m :id)
                                  (:some id-val)
                                    match id-val
                                      (String id) (d! :session/remove-message id)
                                      _ &unit
                                  (:none) &unit
                              _ &unit
                            , &unit
              container ({})
                comp-status store $ [] 40 $ - (browser/viewport-height) 52
                , & $ if dev?
                  []
                    comp-reel
                      [] 0 $ - (browser/viewport-height) 60
                      match store
                        (:some value) (:reel-length value)
                        (:none) 0
                    , content
                  [] content
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) (Option schema/ClientStore) (-> phlox.schema/PhloxElement) (:features :io :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require (respo-ui.core :as ui)
            phlox.core :refer $ defcomp container >> hslx text rect circle
            app.config :refer $ dev?
            app.config :as config
            app.comp.workspace :refer $ comp-workspace
            app.comp.reel :refer $ comp-reel comp-status
            app.comp.signin :refer $ comp-signin
            phlox.comp.messages :refer $ comp-messages
            app.comp.profile :refer $ comp-profile
            app.schema :as schema
            js-ffi.browser :as browser
    'app.comp.profile $ %{} 'FileEntry
      :defs $ {} $ 'comp-profile
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-profile (user)
            container ({})
              comp-button $ {}
                :position $ []
                  - (browser/viewport-width) 90
                  , 16
                :align-right? true
                :text $ :name user
              comp-button $ {}
                :position $ []
                  - (browser/viewport-width) 20
                  , 16
                :align-right? true
                :text "|Log out"
                :color $ hslx 0 80 50
                :on-pointertap $ fn (e d!)
                  fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                  d! :user/log-out None
                  browser/storage-remove! $ :storage-key config/site
                  , &unit
          :examples $ []
          :schema $ quote $ Fn schema/ClientUser (-> phlox.schema/PhloxElement) (:features :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.profile
          :require
            phlox.core :refer $ defcomp container >> hslx text rect circle
            app.config :refer $ dev?
            app.config :as config
            phlox.comp.button :refer $ comp-button
            js-ffi.browser :as browser
            app.schema :as schema
    'app.comp.reel $ %{} 'FileEntry
      :defs $ {}
        'comp-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-reel (position size)
            container
              {} $ :position position
              text $ {}
                :text $ str "|Length: " size
                :position $ [] 0 0
                :style $ {}
                  :fill $ hslx 0 0 100
                  :font-size 14
                  :font-family ui/font-fancy
              rect
                {}
                  :position $ [] 90 0
                  :size $ [] 50 20
                  :fill $ hslx 200 80 50
                  :on $ {} $ :click
                    fn (e d!)
                      fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! :reel/reset None
                      , &unit
                text $ {} (:text |Reset)
                  :position $ [] 6 2
                  :style $ {}
                    :fill $ hslx 0 0 100
                    :font-size 14
                    :font-family ui/font-fancy
              rect
                {}
                  :position $ [] 150 0
                  :size $ [] 50 20
                  :fill $ hslx 200 80 50
                  :on $ {} $ :click
                    fn (e d!)
                      fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! :reel/merge None
                      , &unit
                text $ {} (:text |Merge)
                  :position $ [] 6 2
                  :style $ {}
                    :fill $ hslx 0 0 100
                    :font-size 14
                    :font-family ui/font-fancy
              rect
                {}
                  :position $ [] 210 0
                  :size $ [] 50 20
                  :fill $ hslx 200 80 50
                  :on $ {} $ :click
                    fn (e d!)
                      fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! :effect/persist None
                      , &unit
                text $ {} (:text |Persist)
                  :position $ [] 6 2
                  :style $ {}
                    :fill $ hslx 0 0 100
                    :font-size 14
                    :font-family ui/font-fancy
          :examples $ []
          :schema $ quote $ Fn (List Number) Number (-> phlox.schema/PhloxElement)
        'comp-status $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-status (store position)
            container
              {} $ :position position
              circle $ {}
                :position $ [] 0 0
                :radius 8
                :fill $ match store
                  (:some value) (:color value)
                  (:none) (hslx 0 0 32)
                :on $ {} $ :click
                  fn (e d!)
                    fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                    println store
                    , &unit
              text $ {}
                :position $ [] 20 -10
                :text $ match store
                  (:some value)
                    str (:count value) "| users online."
                  (:none) |Offline
                :style $ {} (:font-family ui/font-fancy)
                  :fill $ hslx 0 0 80
                  :font-size 16
                  :font-weight 500
          :examples $ []
          :schema $ quote $ Fn (Option schema/ClientStore) (List Number) (-> phlox.schema/PhloxElement) (:features :io)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.reel
          :require
            phlox.core :refer $ defcomp container >> hslx text rect circle
            respo-ui.core :as ui
            app.schema :as schema
    'app.comp.signin $ %{} 'FileEntry
      :defs $ {} $ 'comp-signin
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-signin (states)
            let
                cursor $ match (get states :cursor)
                  (:some raw)
                    match raw
                      (List xs)
                        foldl xs
                          assert-type ([]) (List phlox.schema/PhloxChildKey)
                          fn (acc item)
                            fn-type $ Fn (List phlox.schema/PhloxChildKey) phlox.schema/PhloxPropValue $ -> (List phlox.schema/PhloxChildKey)
                            match item
                              (Tag t) (conj acc t)
                              (String s) (conj acc s)
                              (Number n) (conj acc n)
                              (Bool b) (conj acc b)
                              _ acc
                      _ $ assert-type ([]) (List phlox.schema/PhloxChildKey)
                  (:none)
                    assert-type ([]) (List phlox.schema/PhloxChildKey)
                state $ match (get states :data)
                  (:some raw)
                    match raw
                      (Map m)
                        {}
                          :username $ match (get m :username)
                            (:some uv)
                              match uv
                                (String s) s
                                _ |
                            (:none) |
                          :password $ match (get m :password)
                            (:some pv)
                              match pv
                                (String s) s
                                _ |
                            (:none) |
                      _ $ {} (:username |) (:password |)
                  (:none)
                    {} (:username |) (:password |)
                pass $ []
                  .unwrap $ .get state :username
                  .unwrap $ .get state :password
              container ({})
                comp-button $ {}
                  :text $ .unwrap $ .get state :username
                  :position $ [] -200 -100
                  :on-pointertap $ fn (e d!)
                    fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                    request-text! e
                      {} (:placeholder |username)
                        :initial $ .unwrap $ .get state :username
                      fn (result)
                        fn-type $ Fn String $ -> Unit
                        d! cursor $ .assoc state :username result
                        , &unit
                    , &unit
                comp-button $ {}
                  :text $ .unwrap $ .get state :password
                  :position $ [] -200 -40
                  :on-pointertap $ fn (e d!)
                    fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                    request-text! e
                      {} (:placeholder |password)
                        :initial $ .unwrap $ .get state :password
                      fn (result)
                        fn-type $ Fn String $ -> Unit
                        d! cursor $ .assoc state :password result
                        , &unit
                    , &unit
                comp-button $ {} (:text "|Sign up")
                  :position $ [] -100 20
                  :on-pointertap $ fn (e d!)
                    fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                    d! :user/sign-up $ []
                      .unwrap $ .get state :username
                      .unwrap $ .get state :password
                    browser/storage-set! (:storage-key config/site) (format-cirru-edn pass)
                    , &unit
                comp-button $ {} (:text "|Log in")
                  :position $ [] -30 20
                  :on-pointertap $ fn (e d!)
                    fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                    d! :user/log-in $ []
                      .unwrap $ .get state :username
                      .unwrap $ .get state :password
                    browser/storage-set! (:storage-key config/site) (format-cirru-edn pass)
                    , &unit
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) (-> phlox.schema/PhloxElement) (:features :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.signin
          :require
            phlox.core :refer $ defcomp >> container hslx text rect circle create-list
            app.config :refer $ dev?
            app.config :as config
            phlox.comp.button :refer $ comp-button
            phlox.input :refer $ request-text!
            app.schema :as schema
            js-ffi.browser :as browser
    'app.comp.workspace $ %{} 'FileEntry
      :defs $ {} $ 'comp-workspace
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-workspace (states points)
            container
              {} $ :position $ [] -400 -300
              comp-button $ {} (:text |Add)
                :position $ [] 160 0
                :on-pointertap $ fn (e d!)
                  fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                  d! :workspace/add-point None
                  , &unit
              rect
                {}
                  :position $ [] 0 0
                  :size $ [] 120 40
                  :line-style $ {}
                    :color $ hslx 0 80 60
                    :alpha 1
                    :width 2
                text $ {} (:text "|drag here to remove..")
                  :position $ [] 4 10
                  :style $ {}
                    :fill $ hslx 0 80 100
                    :font-size 12
              create-list :container ({})
                -> points (.keys) (.to-list)
                  .map $ fn (k)
                    fn-type $ Fn String $ -> (Tuple String phlox.schema/PhloxElement)
                    let
                        point $ .unwrap $ .get points k
                      [] k $ container ({})
                        comp-drag-point (>> states k)
                          {} (:position point) (:radius 4) (:hide-text? true)
                            :on-change $ fn (position d!)
                              fn-type $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                              match position
                                (List xs)
                                  if
                                    = 2 $ .len xs
                                    d! :workspace/update-point $ [] k xs
                                    raise "|Expected two point coordinates"
                                _ $ raise "|Expected point coordinate list"
                              , &unit
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
            Map String $ List Number
            -> phlox.schema/PhloxElement
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.workspace
          :require
            phlox.core :refer $ defcomp >> container hslx text rect circle create-list
            phlox.comp.drag-point :refer $ comp-drag-point
            phlox.comp.button :refer $ comp-button
            app.schema :as schema
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'Site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Site (:port Number) (:title String) (:icon String) (:dev-ui String) (:release-ui String) (:cdn-url String) (:theme String) (:storage-key String) (:storage-file String)
          :examples $ []
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            Site :port 11019 :title "|Cumulo Phlox" :icon |http://cdn.tiye.me/logo/cumulo.png :dev-ui |http://localhost:8100/main.css :release-ui |http://cdn.tiye.me/favored-fonts/main.css :cdn-url |http://cdn.tiye.me/cumulo-phlox-workflow/ :theme |#eeeeff :storage-key |cumulo-phlox-workflow :storage-file |storage.cirru
          :examples $ []
          :schema $ quote Site
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'ClientPacket $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ClientPacket (:op app.schema/Op)
          :examples $ []
          :schema $ quote EnumDef
        'ClientStore $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ClientStore (:logged-in? Bool) (:session app.schema/Session)
            :user $ Option app.schema/ClientUser
            :router app.schema/Router
            :count Number
            :color Number
            :reel-length Number
            :points $ Map String $ List Number
          :examples $ []
          :schema $ quote StructDef
        'ClientUser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ClientUser (:name String) (:id String)
            :nickname $ Option String
            :avatar $ Option String
          :examples $ []
          :schema $ quote StructDef
        'Db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Db
            :sessions $ Map Number app.schema/Session
            :users $ Map String app.schema/User
            :points $ Map String $ List Number
          :examples $ []
          :schema $ quote StructDef
        'Message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Message (:id String) (:text String)
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op (:session/connect) (:session/disconnect) (:session/remove-message String) (:user/log-in String String) (:user/sign-up String String) (:user/log-out) (:router/change app.schema/Router) (:effect/persist) (:reel/reset) (:reel/merge) (:workspace/add-point)
            :workspace/update-point String $ List Number
          :examples $ []
          :schema $ quote EnumDef
        'Router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Router (:name Tag)
            :title $ Option String
            :data $ Option recollect.edn-diff/TwigVal
            :router $ Option app.schema/Router
          :examples $ []
          :schema $ quote StructDef
        'ServerPacket $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ServerPacket
            :patch $ List recollect.edn-diff/TwigChange
          :examples $ []
          :schema $ quote EnumDef
        'Session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Session
            :user-id $ Option String
            :id $ Option Number
            :nickname $ Option String
            :router app.schema/Router
            :messages $ Map String app.schema/Message
          :examples $ []
          :schema $ quote StructDef
        'User $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct User (:name String) (:id String)
            :nickname $ Option String
            :avatar $ Option String
            :password String
          :examples $ []
          :schema $ quote StructDef
        'apply-store-patch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn apply-store-patch (store changes)
            match
              try-patch-twig-val
                match store
                  (:some value) (client-store->twig-val value)
                  (:none) (TwigVal :nil)
                , changes
              (:err detail)
                Result :err $ twig-patch-error-message detail
              (:ok next-twig) (twig-val->client-store next-twig)
          :examples $ []
          :schema $ quote $ Fn (Option ClientStore) (List TwigChange)
            -> $ Result ClientStore String
          :tests $ [] $ %{} 'TestEntry
            :name |roundtrips-initial-profile-and-point-wire-patches
            :code $ quote $ let
                receive $ fn (store text)
                  fn-type $ Fn (Option ClientStore) String $ -> (Result ClientStore String)
                  match (try-parse-cirru-edn-as text app.schema/ServerPacket)
                    (:err detail) (Result :err detail)
                    (:ok packet)
                      match packet $
                        :patch changes
                        apply-store-patch store changes
                base $ ClientStore :logged-in? true :session
                  struct-with session
                    :id $ Some 1
                    :user-id $ Some |u1
                    :messages $ {} $ |m1 (Message :id |m1 :text |hello)
                  , :user
                    Some $ ClientUser :name |demo :id |u1 :nickname (Some |nick) :avatar None
                    , :router router :count 1 :color 0xcc22bb :reel-length 0 :points $ {}
                      |a $ [] 320 80
                next $ struct-with base
                  :router $ struct-with router (:name :profile)
                    :router $ Some $ struct-with router (:name :home)
                    :data $ Some $ TwigVal :map
                      []
                        twig-entry-tag |label $ TwigVal :string |demo
                        twig-entry-tag |message $ TwigVal :map $ []
                          twig-entry-tag |id $ TwigVal :string |opaque
                          twig-entry-tag |text $ TwigVal :string |payload
                  :reel-length 1
                  :points $ {} $ |a ([] 200 90)
                initial $ receive None $ format-cirru-edn
                  ServerPacket :patch $ diff-twig-val (TwigVal :nil) (client-store->twig-val base)
                updated $ match initial
                  (:err detail) (raise detail)
                  (:ok store)
                    receive (Some store)
                      format-cirru-edn $ ServerPacket :patch $ diff-twig-val (client-store->twig-val base) (client-store->twig-val next)
              assert= (Result :ok base) initial
              assert= (Result :ok next) updated
            :tags $ #{} :client :server
        'client-store->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn client-store->twig-val (store)
            let
                points $ :points store
                point-entries $ -> points (.keys) (.to-list)
                  .map $ fn (k)
                    fn-type $ Fn String $ -> TwigEntry
                    let
                        pt $ .unwrap $ .get points k
                      twig-entry-str k $ TwigVal :list $ .map pt
                        fn (n)
                          fn-type $ Fn Number $ -> TwigVal
                          TwigVal :number n
                user-val $ match (:user store)
                  (:none) (TwigVal :nil)
                  (:some u)
                    TwigVal :map $ []
                      twig-entry-tag |name $ TwigVal :string $ :name u
                      twig-entry-tag |id $ TwigVal :string $ :id u
                      twig-entry-tag |nickname $ twig-opt-str $ :nickname u
                      twig-entry-tag |avatar $ twig-opt-str $ :avatar u
              TwigVal :map $ []
                twig-entry-tag |logged-in? $ TwigVal :bool $ :logged-in? store
                twig-entry-tag |session $ session->twig-val $ :session store
                twig-entry-tag |user user-val
                twig-entry-tag |router $ router->twig-val $ :router store
                twig-entry-tag |count $ TwigVal :number $ :count store
                twig-entry-tag |color $ TwigVal :number $ :color store
                twig-entry-tag |reel-length $ TwigVal :number $ :reel-length store
                twig-entry-tag |points $ TwigVal :map point-entries
          :examples $ []
          :schema $ quote $ Fn ClientStore (-> TwigVal)
        'client-wire-classes $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def client-wire-classes
            {}
              :Option $ any:box $ assert-type None (Option Unit)
              :TwigChange $ any:box $ TwigChange :vec-drop 0
              :TwigKey $ any:box $ TwigKey :tag |
              :TwigVal $ any:box $ TwigVal :nil
              :TwigEntry $ any:box $ TwigEntry :key (TwigKey :tag |) :val (TwigVal :nil)
              :Router $ any:box router
              :Session $ any:box session
              :Message $ any:box $ Message :id | :text |
              :ClientUser $ any:box $ ClientUser :name | :id | :nickname None :avatar None
              :ClientStore $ any:box $ ClientStore :logged-in? false :session session :user None :router router :count 0 :color 0 :reel-length 0 :points ({})
          :examples $ []
          :schema $ quote $ Map Tag Any
        'database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def database
            Db :sessions ({}) :users ({}) :points $ {}
          :examples $ []
          :schema $ quote Db
        'decode-server-packet $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-server-packet (value)
            match (try-struct->map value)
              (:some source)
                match (get source :kind)
                  (:none) (Result :err "|Server packet missing :kind")
                  (:some raw-kind)
                    match (try-decode-map-as raw-kind 'Tag)
                      (:err detail) (Result :err detail)
                      (:ok kind)
                        match kind
                          :patch $ match (get source :data)
                            (:none) (Result :err "|Server patch packet missing :data")
                            (:some raw-data)
                              match
                                try-decode-map-as raw-data $ List recollect.edn-diff/TwigChange
                                (:ok changes)
                                  Result :ok $ ServerPacket :patch changes
                                (:err detail) (Result :err detail)
                          _ $ Result :err "|Unknown server packet kind"
              (:none)
                match
                  try-decode-map-as value $ Map Tag Dynamic
                  (:err detail) (Result :err detail)
                  (:ok source)
                    match (get source :kind)
                      (:none) (Result :err "|Server packet missing :kind")
                      (:some raw-kind)
                        match (try-decode-map-as raw-kind 'Tag)
                          (:err detail) (Result :err detail)
                          (:ok kind)
                            match kind
                              :patch $ match (get source :data)
                                (:none) (Result :err "|Server patch packet missing :data")
                                (:some raw-data)
                                  match
                                    try-decode-map-as raw-data $ List recollect.edn-diff/TwigChange
                                    (:ok changes)
                                      Result :ok $ ServerPacket :patch changes
                                    (:err detail) (Result :err detail)
                              _ $ Result :err "|Unknown server packet kind"
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result ServerPacket String
            :generics Input
            :open :decode
        'make-op-wire $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn make-op-wire (op-tag data)
            {}
              :kind $ any:box :op
              :op $ any:box op-tag
              :data data
          :examples $ []
          :schema $ quote $ Fn Tag Any
            -> $ Map Tag Any
        'op-wire $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn op-wire (op)
            match op
              (:session/connect)
                make-op-wire :session/connect $ any:box &unit
              (:session/disconnect)
                make-op-wire :session/disconnect $ any:box &unit
              (:user/log-out)
                make-op-wire :user/log-out $ any:box &unit
              (:effect/persist)
                make-op-wire :effect/persist $ any:box &unit
              (:reel/reset)
                make-op-wire :reel/reset $ any:box &unit
              (:reel/merge)
                make-op-wire :reel/merge $ any:box &unit
              (:user/log-in username password)
                make-op-wire :user/log-in $ any:box $ [] username password
              (:user/sign-up username password)
                make-op-wire :user/sign-up $ any:box $ [] username password
              (:router/change router)
                make-op-wire :router/change $ any:box router
              (:session/remove-message id)
                make-op-wire :session/remove-message $ any:box $ {} (:id id)
              (:workspace/add-point)
                make-op-wire :workspace/add-point $ any:box &unit
              (:workspace/update-point key point)
                make-op-wire :workspace/update-point $ any:box $ assert-type ([] key point)
                  Tuple String $ List Number
          :examples $ []
          :schema $ quote $ Fn Op
            -> $ Map Tag Any
        'parse-client-packet $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-client-packet (text)
            match (edn:parse text)
              (:err detail) (Result :err detail)
              (:ok edn-v)
                match (edn->twig-val edn-v)
                  (:err detail) (Result :err detail)
                  (:ok tv)
                    match tv
                      (:map entries)
                        let
                            kind-res $ match
                              twig-map-find entries $ TwigKey :tag |kind
                              (:some kv)
                                match kv
                                  (:tag t) (Result :ok t)
                                  _ $ Result :err "|Client packet :kind must be a tag"
                              (:none) (Result :err "|Client packet missing :kind")
                            op-res $ match
                              twig-map-find entries $ TwigKey :tag |op
                              (:some ov)
                                match ov
                                  (:tag t)
                                    Result :ok $ to-tag t
                                  _ $ Result :err "|Client packet :op must be a tag"
                              (:none) (Result :err "|Client packet missing :op")
                            data-val $ .unwrap-or
                              twig-map-find entries $ TwigKey :tag |data
                              TwigVal :nil
                          match kind-res
                            (:err detail) (Result :err detail)
                            (:ok kind)
                              if (= kind |op)
                                match op-res
                                  (:err detail) (Result :err detail)
                                  (:ok op-tag)
                                    match
                                      match op-tag
                                        :session/connect $ match data-val
                                          (:nil)
                                            Result :ok $ Op :session/connect
                                          _ $ Result :err "|Expected nil data for :session/connect"
                                        :session/disconnect $ match data-val
                                          (:nil)
                                            Result :ok $ Op :session/disconnect
                                          _ $ Result :err "|Expected nil data for :session/disconnect"
                                        :user/log-out $ match data-val
                                          (:nil)
                                            Result :ok $ Op :user/log-out
                                          _ $ Result :err "|Expected nil data for :user/log-out"
                                        :effect/persist $ match data-val
                                          (:nil)
                                            Result :ok $ Op :effect/persist
                                          _ $ Result :err "|Expected nil data for :effect/persist"
                                        :reel/reset $ match data-val
                                          (:nil)
                                            Result :ok $ Op :reel/reset
                                          _ $ Result :err "|Expected nil data for :reel/reset"
                                        :reel/merge $ match data-val
                                          (:nil)
                                            Result :ok $ Op :reel/merge
                                          _ $ Result :err "|Expected nil data for :reel/merge"
                                        :workspace/add-point $ match data-val
                                          (:nil)
                                            Result :ok $ Op :workspace/add-point
                                          _ $ Result :err "|Expected nil data for :workspace/add-point"
                                        :user/log-in $ match data-val
                                          (:list xs)
                                            if
                                              = 2 $ .len xs
                                              match
                                                .unwrap $ get xs 0
                                                (:string u)
                                                  match
                                                    .unwrap $ get xs 1
                                                    (:string p)
                                                      Result :ok $ Op :user/log-in u p
                                                    _ $ Result :err "|Password must be string"
                                                _ $ Result :err "|Username must be string"
                                              Result :err "|Expected [username password]"
                                          _ $ Result :err "|Expected [username password] list"
                                        :user/sign-up $ match data-val
                                          (:list xs)
                                            if
                                              = 2 $ .len xs
                                              match
                                                .unwrap $ get xs 0
                                                (:string u)
                                                  match
                                                    .unwrap $ get xs 1
                                                    (:string p)
                                                      Result :ok $ Op :user/sign-up u p
                                                    _ $ Result :err "|Password must be string"
                                                _ $ Result :err "|Username must be string"
                                              Result :err "|Expected [username password]"
                                          _ $ Result :err "|Expected [username password] list"
                                        :session/remove-message $ match data-val
                                          (:string id)
                                            Result :ok $ Op :session/remove-message id
                                          (:map mentries)
                                            match
                                              twig-map-find mentries $ TwigKey :tag |id
                                              (:some fv)
                                                match fv
                                                  (:string id)
                                                    Result :ok $ Op :session/remove-message id
                                                  _ $ Result :err "|Message :id must be string"
                                              (:none) (Result :err "|Message payload missing :id")
                                          _ $ Result :err "|Expected string or map for :session/remove-message"
                                        :router/change $ match (twig-val->router data-val)
                                          (:ok r)
                                            Result :ok $ Op :router/change r
                                          (:err detail) (Result :err detail)
                                        :workspace/update-point $ match data-val
                                          (:list xs)
                                            if
                                              = 2 $ .len xs
                                              match
                                                .unwrap $ get xs 0
                                                (:string k)
                                                  match
                                                    .unwrap $ get xs 1
                                                    (:list coords)
                                                      if
                                                        = 2 $ .len coords
                                                        match
                                                          .unwrap $ get coords 0
                                                          (:number x)
                                                            match
                                                              .unwrap $ get coords 1
                                                              (:number y)
                                                                Result :ok $ Op :workspace/update-point k $ [] x y
                                                              _ $ Result :err "|Point y must be number"
                                                          _ $ Result :err "|Point x must be number"
                                                        Result :err "|Expected 2 point coordinates"
                                                    _ $ Result :err "|Point coordinates must be list"
                                                _ $ Result :err "|Point key must be string"
                                              Result :err "|Expected [key [x y]]"
                                          _ $ Result :err "|Expected list for :workspace/update-point"
                                        _ $ Result :err $ str "|Unknown client operation: " op-tag
                                      (:ok op)
                                        Result :ok $ ClientPacket :op op
                                      (:err detail) (Result :err detail)
                                Result :err "|Unknown client packet kind"
                      _ $ Result :err "|Client packet must be a map"
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result ClientPacket String
          :tests $ [] $ %{} 'TestEntry (:name |preserves-account-message-and-point-wire)
            :code $ quote $ do
              assert=
                Result :ok $ ClientPacket :op $ Op :user/log-in |demo |pw
                parse-client-packet "|{} (:kind :op) (:op :user/log-in) (:data ([] |demo |pw))"
              assert=
                Result :ok $ ClientPacket :op $ Op :workspace/add-point
                parse-client-packet "|{} (:kind :op) (:op :workspace/add-point) (:data nil)"
              assert=
                Result :ok $ ClientPacket :op $ Op :workspace/update-point |a ([] 120 90)
                parse-client-packet "|{} (:kind :op) (:op :workspace/update-point) (:data ([] |a ([] 120 90)))"
              assert=
                Result :ok $ ClientPacket :op $ Op :session/remove-message |m1
                parse-client-packet "|{} (:kind :op) (:op :session/remove-message) (:data ({} (:id |m1) (:text |hello)))"
              match
                parse-client-packet "|{} (:kind :op) (:op :workspace/update-point) (:data ([] |a ([] 120 |bad)))"
                (:ok _) (raise "|Expected invalid coordinate rejection")
                (:err _) &unit
            :tags $ #{} :server
        'parse-database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-database (text)
            match (try-parse-cirru-edn-as text app.schema/Db)
              (:ok db) (Result :ok db)
              (:err _)
                match (edn:parse text)
                  (:err detail) (Result :err detail)
                  (:ok edn-v)
                    match (edn->twig-val edn-v)
                      (:err detail) (Result :err detail)
                      (:ok tv) (twig-val->db tv)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result Db String
          :tests $ []
            %{} 'TestEntry (:name |legacy-users-sessions-points-roundtrip)
              :code $ quote $ match
                app.schema/parse-database "|{} (:users ({} (|u1 ({} (:id |u1) (:name |demo) (:nickname |nick) (:avatar nil) (:password |hash))))) (:sessions ({} (1 ({} (:id 1) (:user-id |u1) (:nickname nil) (:router ({} (:name :home) (:data nil) (:router nil))) (:messages ({})))))) (:points ({} (|a ([] 320 80))))"
                (:err detail) (raise detail)
                (:ok db)
                  do
                    assert= ([] 320 80)
                      .unwrap $ get (:points db) |a
                    assert= |demo $ :name $ .unwrap
                      get (:users db) |u1
                    assert= None $ :avatar $ .unwrap
                      get (:users db) |u1
                    assert= (Some |u1)
                      :user-id $ .unwrap $ get (:sessions db) 1
                    assert= (Result :ok db)
                      app.schema/parse-database $ format-cirru-edn db
              :tags $ #{} :storage
            %{} 'TestEntry (:name |reject-invalid-stored-values)
              :code $ quote $ do
                match
                  app.schema/parse-database "|{} (:users ({} (|u1 ({} (:id |u1) (:name |demo) (:password 42)))))"
                  (:ok db) (raise |Unexpected-success)
                  (:err detail) &unit
                match (app.schema/parse-database "|{} (:points ({} (|a ([] 320 |bad))))")
                  (:ok db) (raise |Unexpected-success)
                  (:err detail) &unit
                match (app.schema/parse-database "|{} (:unexpected |keep-me)")
                  (:ok db) (raise |Unexpected-success)
                  (:err detail) &unit
              :tags $ #{} :storage
        'router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def router
            Router :name :home :title None :data None :router None
          :examples $ []
          :schema $ quote Router
        'router->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn router->twig-val (r)
            TwigVal :map $ []
              twig-entry-tag |name $ TwigVal :tag $ slice
                str $ :name r
                , 1
              twig-entry-tag |title $ twig-opt-str $ :title r
              twig-entry-tag |data $ match (:data r)
                (:some v) v
                (:none) (TwigVal :nil)
              twig-entry-tag |router $ match (:router r)
                (:some child) (router->twig-val child)
                (:none) (TwigVal :nil)
          :examples $ []
          :schema $ quote $ Fn Router (-> TwigVal)
        'session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def session
            Session :user-id None :id None :nickname None :router router :messages $ {}
          :examples $ []
          :schema $ quote Session
        'session->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn session->twig-val (s)
            let
                msgs $ :messages s
                msg-entries $ -> msgs (.keys) (.to-list)
                  .map $ fn (k)
                    fn-type $ Fn String $ -> TwigEntry
                    let
                        m $ .unwrap $ .get msgs k
                      twig-entry-str k $ TwigVal :map $ []
                        twig-entry-tag |id $ TwigVal :string $ :id m
                        twig-entry-tag |text $ TwigVal :string $ :text m
              TwigVal :map $ []
                twig-entry-tag |user-id $ twig-opt-str $ :user-id s
                twig-entry-tag |id $ match (:id s)
                  (:some n) (TwigVal :number n)
                  (:none) (TwigVal :nil)
                twig-entry-tag |nickname $ twig-opt-str $ :nickname s
                twig-entry-tag |router $ router->twig-val $ :router s
                twig-entry-tag |messages $ TwigVal :map msg-entries
          :examples $ []
          :schema $ quote $ Fn Session (-> TwigVal)
        'twig-val->client-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-val->client-store (v)
            match v
              (:map entries)
                let
                    logged-in-res $ match
                      twig-map-find entries $ TwigKey :tag |logged-in?
                      (:some val)
                        match val
                          (:bool b) (Result :ok b)
                          _ $ Result :err "|ClientStore :logged-in? must be bool"
                      (:none) (Result :err "|ClientStore missing :logged-in?")
                    session-res $ match
                      twig-map-find entries $ TwigKey :tag |session
                      (:some val) (twig-val->session val)
                      (:none) (Result :err "|ClientStore missing :session")
                    user-res $ match
                      twig-map-find entries $ TwigKey :tag |user
                      (:none) (Result :ok None)
                      (:some val)
                        match val
                          (:nil) (Result :ok None)
                          (:map uentries)
                            let
                                uname $ match
                                  twig-map-find uentries $ TwigKey :tag |name
                                  (:some fv)
                                    match fv
                                      (:string s) (Result :ok s)
                                      _ $ Result :err "|ClientUser :name must be string"
                                  (:none) (Result :err "|ClientUser missing :name")
                                uid $ match
                                  twig-map-find uentries $ TwigKey :tag |id
                                  (:some fv)
                                    match fv
                                      (:string s) (Result :ok s)
                                      _ $ Result :err "|ClientUser :id must be string"
                                  (:none) (Result :err "|ClientUser missing :id")
                                unick $ match
                                  twig-map-find uentries $ TwigKey :tag |nickname
                                  (:none) (Result :ok None)
                                  (:some fv)
                                    match fv
                                      (:nil) (Result :ok None)
                                      (:string s)
                                        Result :ok $ Some s
                                      _ $ Result :err "|ClientUser :nickname must be string or nil"
                                uavatar $ match
                                  twig-map-find uentries $ TwigKey :tag |avatar
                                  (:none) (Result :ok None)
                                  (:some fv)
                                    match fv
                                      (:nil) (Result :ok None)
                                      (:string s)
                                        Result :ok $ Some s
                                      _ $ Result :err "|ClientUser :avatar must be string or nil"
                              match uname
                                (:err e) (Result :err e)
                                (:ok n-val)
                                  match uid
                                    (:err e) (Result :err e)
                                    (:ok i-val)
                                      match unick
                                        (:err e) (Result :err e)
                                        (:ok nick-val)
                                          match uavatar
                                            (:err e) (Result :err e)
                                            (:ok av-val)
                                              Result :ok $ Some $ ClientUser :name n-val :id i-val :nickname nick-val :avatar av-val
                          _ $ Result :err "|ClientStore :user must be map or nil"
                    router-res $ match
                      twig-map-find entries $ TwigKey :tag |router
                      (:some val) (twig-val->router val)
                      (:none) (Result :err "|ClientStore missing :router")
                    count-res $ match
                      twig-map-find entries $ TwigKey :tag |count
                      (:some val)
                        match val
                          (:number n) (Result :ok n)
                          _ $ Result :err "|ClientStore :count must be number"
                      (:none) (Result :err "|ClientStore missing :count")
                    color-res $ match
                      twig-map-find entries $ TwigKey :tag |color
                      (:some val)
                        match val
                          (:number n) (Result :ok n)
                          _ $ Result :err "|ClientStore :color must be number"
                      (:none) (Result :err "|ClientStore missing :color")
                    reel-res $ match
                      twig-map-find entries $ TwigKey :tag |reel-length
                      (:some val)
                        match val
                          (:number n) (Result :ok n)
                          _ $ Result :err "|ClientStore :reel-length must be number"
                      (:none) (Result :err "|ClientStore missing :reel-length")
                    points-res $ match
                      twig-map-find entries $ TwigKey :tag |points
                      (:none)
                        Result :ok $ assert-type ({})
                          Map String $ List Number
                      (:some val)
                        match val
                          (:map pentries)
                            let
                                init $ Result :ok $ assert-type ({})
                                  Map String $ List Number
                              foldl pentries init $ fn (acc entry)
                                fn-type $ Fn
                                  Result
                                    Map String $ List Number
                                    , String
                                  , TwigEntry $ ->
                                    Result
                                      Map String $ List Number
                                      , String
                                match acc
                                  (:err e) (Result :err e)
                                  (:ok m)
                                    match (:key entry)
                                      (:string k)
                                        match (:val entry)
                                          (:list nums)
                                            let
                                                ninit $ Result :ok $ assert-type ([]) (List Number)
                                                nres $ foldl nums ninit $ fn (nacc item)
                                                  fn-type $ Fn
                                                    Result (List Number) String
                                                    , TwigVal $ ->
                                                      Result (List Number) String
                                                  match nacc
                                                    (:err e) (Result :err e)
                                                    (:ok xs)
                                                      match item
                                                        (:number n)
                                                          Result :ok $ conj xs n
                                                        _ $ Result :err "|Point coordinate must be number"
                                              match nres
                                                (:err e) (Result :err e)
                                                (:ok pt)
                                                  Result :ok $ .assoc m k pt
                                          _ $ Result :err "|Point value must be list"
                                      _ $ Result :err "|Point key must be string"
                          _ $ Result :err "|ClientStore :points must be map"
                  match logged-in-res
                    (:err e) (Result :err e)
                    (:ok logged-in?)
                      match session-res
                        (:err e) (Result :err e)
                        (:ok s)
                          match user-res
                            (:err e) (Result :err e)
                            (:ok u)
                              match router-res
                                (:err e) (Result :err e)
                                (:ok r)
                                  match count-res
                                    (:err e) (Result :err e)
                                    (:ok cnt)
                                      match color-res
                                        (:err e) (Result :err e)
                                        (:ok col)
                                          match reel-res
                                            (:err e) (Result :err e)
                                            (:ok rl)
                                              match points-res
                                                (:err e) (Result :err e)
                                                (:ok pts)
                                                  Result :ok $ ClientStore :logged-in? logged-in? :session s :user u :router r :count cnt :color col :reel-length rl :points pts
              _ $ Result :err "|ClientStore must be a map"
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result ClientStore String
        'twig-val->db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-val->db (v)
            match v
              (:map entries)
                let
                    allowed-ok $ foldl entries true $ fn (ok entry)
                      fn-type $ Fn Bool TwigEntry $ -> Bool
                      if (not ok) false $ match (:key entry)
                        (:tag k)
                          or (= k |users) (= k |sessions) (= k |points)
                        _ false
                  if (not allowed-ok) (Result :err "|Unexpected field in stored Db")
                    let
                        users-res $ match
                          twig-map-find entries $ TwigKey :tag |users
                          (:none)
                            Result :ok $ assert-type ({}) (Map String User)
                          (:some uv)
                            match uv
                              (:map uentries)
                                let
                                    init $ Result :ok $ assert-type ({}) (Map String User)
                                  foldl uentries init $ fn (acc entry)
                                    fn-type $ Fn
                                      Result (Map String User) String
                                      , TwigEntry $ ->
                                        Result (Map String User) String
                                    match acc
                                      (:err e) (Result :err e)
                                      (:ok m)
                                        match (:key entry)
                                          (:string k)
                                            match (:val entry)
                                              (:map ufields)
                                                let
                                                    uid $ match
                                                      twig-map-find ufields $ TwigKey :tag |id
                                                      (:some fv)
                                                        match fv
                                                          (:string s) (Result :ok s)
                                                          _ $ Result :err "|User :id must be string"
                                                      (:none) (Result :err "|User missing :id")
                                                    uname $ match
                                                      twig-map-find ufields $ TwigKey :tag |name
                                                      (:some fv)
                                                        match fv
                                                          (:string s) (Result :ok s)
                                                          _ $ Result :err "|User :name must be string"
                                                      (:none) (Result :err "|User missing :name")
                                                    upw $ match
                                                      twig-map-find ufields $ TwigKey :tag |password
                                                      (:some fv)
                                                        match fv
                                                          (:string s) (Result :ok s)
                                                          _ $ Result :err "|User :password must be string"
                                                      (:none) (Result :err "|User missing :password")
                                                    unick $ match
                                                      twig-map-find ufields $ TwigKey :tag |nickname
                                                      (:none) (Result :ok None)
                                                      (:some fv)
                                                        match fv
                                                          (:nil) (Result :ok None)
                                                          (:string s)
                                                            Result :ok $ Some s
                                                          _ $ Result :err "|User :nickname must be string or nil"
                                                    uav $ match
                                                      twig-map-find ufields $ TwigKey :tag |avatar
                                                      (:none) (Result :ok None)
                                                      (:some fv)
                                                        match fv
                                                          (:nil) (Result :ok None)
                                                          (:string s)
                                                            Result :ok $ Some s
                                                          _ $ Result :err "|User :avatar must be string or nil"
                                                  match uid
                                                    (:err e) (Result :err e)
                                                    (:ok id-val)
                                                      match uname
                                                        (:err e) (Result :err e)
                                                        (:ok name-val)
                                                          match upw
                                                            (:err e) (Result :err e)
                                                            (:ok pw-val)
                                                              match unick
                                                                (:err e) (Result :err e)
                                                                (:ok nick-val)
                                                                  match uav
                                                                    (:err e) (Result :err e)
                                                                    (:ok av-val)
                                                                      Result :ok $ .assoc m k $ User :id id-val :name name-val :password pw-val :nickname nick-val :avatar av-val
                                              _ $ Result :err "|User entry must be map"
                                          _ $ Result :err "|User key must be string"
                              _ $ Result :err "|Db :users must be map"
                        sessions-res $ match
                          twig-map-find entries $ TwigKey :tag |sessions
                          (:none)
                            Result :ok $ assert-type ({}) (Map Number Session)
                          (:some sv)
                            match sv
                              (:map sentries)
                                let
                                    init $ Result :ok $ assert-type ({}) (Map Number Session)
                                  foldl sentries init $ fn (acc entry)
                                    fn-type $ Fn
                                      Result (Map Number Session) String
                                      , TwigEntry $ ->
                                        Result (Map Number Session) String
                                    match acc
                                      (:err e) (Result :err e)
                                      (:ok m)
                                        match (:key entry)
                                          (:number k)
                                            match
                                              twig-val->session $ :val entry
                                              (:err e) (Result :err e)
                                              (:ok s)
                                                Result :ok $ .assoc m k s
                                          _ $ Result :err "|Session key must be number"
                              _ $ Result :err "|Db :sessions must be map"
                        points-res $ match
                          twig-map-find entries $ TwigKey :tag |points
                          (:none)
                            Result :ok $ assert-type ({})
                              Map String $ List Number
                          (:some pv)
                            match pv
                              (:map pentries)
                                let
                                    init $ Result :ok $ assert-type ({})
                                      Map String $ List Number
                                  foldl pentries init $ fn (acc entry)
                                    fn-type $ Fn
                                      Result
                                        Map String $ List Number
                                        , String
                                      , TwigEntry $ ->
                                        Result
                                          Map String $ List Number
                                          , String
                                    match acc
                                      (:err e) (Result :err e)
                                      (:ok m)
                                        match (:key entry)
                                          (:string k)
                                            match (:val entry)
                                              (:list nums)
                                                let
                                                    ninit $ Result :ok $ assert-type ([]) (List Number)
                                                    nres $ foldl nums ninit $ fn (nacc item)
                                                      fn-type $ Fn
                                                        Result (List Number) String
                                                        , TwigVal $ ->
                                                          Result (List Number) String
                                                      match nacc
                                                        (:err e) (Result :err e)
                                                        (:ok xs)
                                                          match item
                                                            (:number n)
                                                              Result :ok $ conj xs n
                                                            _ $ Result :err "|Point coordinate must be number"
                                                  match nres
                                                    (:err e) (Result :err e)
                                                    (:ok pt)
                                                      Result :ok $ .assoc m k pt
                                              _ $ Result :err "|Point value must be list"
                                          _ $ Result :err "|Point key must be string"
                              _ $ Result :err "|Db :points must be map"
                      match users-res
                        (:err e) (Result :err e)
                        (:ok users)
                          match sessions-res
                            (:err e) (Result :err e)
                            (:ok sessions)
                              match points-res
                                (:err e) (Result :err e)
                                (:ok points)
                                  Result :ok $ Db :users users :sessions sessions :points points
              _ $ Result :err "|Db must be a map"
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result Db String
        'twig-val->router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-val->router (v)
            match v
              (:map entries)
                let
                    name-res $ match
                      twig-map-find entries $ TwigKey :tag |name
                      (:some val)
                        match val
                          (:tag t)
                            Result :ok $ to-tag t
                          _ $ Result :err "|Router :name must be a tag"
                      (:none) (Result :err "|Router missing :name")
                    title-res $ match
                      twig-map-find entries $ TwigKey :tag |title
                      (:none) (Result :ok None)
                      (:some val)
                        match val
                          (:nil) (Result :ok None)
                          (:string s)
                            Result :ok $ Some s
                          _ $ Result :err "|Router :title must be string or nil"
                    data-opt $ match
                      twig-map-find entries $ TwigKey :tag |data
                      (:none) None
                      (:some val)
                        match val
                          (:nil) None
                          _ $ Some val
                    child-res $ match
                      twig-map-find entries $ TwigKey :tag |router
                      (:none) (Result :ok None)
                      (:some val)
                        match val
                          (:nil) (Result :ok None)
                          _ $ .map (twig-val->router val)
                            fn (child)
                              fn-type $ Fn Router $ -> (Option Router)
                              Some child
                  match name-res
                    (:err e) (Result :err e)
                    (:ok name)
                      match title-res
                        (:err e) (Result :err e)
                        (:ok title)
                          match child-res
                            (:err e) (Result :err e)
                            (:ok child)
                              Result :ok $ Router :name name :title title :data data-opt :router child
              _ $ Result :err "|Router must be a map"
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result Router String
        'twig-val->session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-val->session (v)
            match v
              (:map entries)
                let
                    user-id-res $ match
                      twig-map-find entries $ TwigKey :tag |user-id
                      (:none) (Result :ok None)
                      (:some val)
                        match val
                          (:nil) (Result :ok None)
                          (:string s)
                            Result :ok $ Some s
                          _ $ Result :err "|Session :user-id must be string or nil"
                    id-res $ match
                      twig-map-find entries $ TwigKey :tag |id
                      (:none) (Result :ok None)
                      (:some val)
                        match val
                          (:nil) (Result :ok None)
                          (:number n)
                            Result :ok $ Some n
                          _ $ Result :err "|Session :id must be number or nil"
                    nickname-res $ match
                      twig-map-find entries $ TwigKey :tag |nickname
                      (:none) (Result :ok None)
                      (:some val)
                        match val
                          (:nil) (Result :ok None)
                          (:string s)
                            Result :ok $ Some s
                          _ $ Result :err "|Session :nickname must be string or nil"
                    router-res $ match
                      twig-map-find entries $ TwigKey :tag |router
                      (:none) (Result :ok router)
                      (:some val) (twig-val->router val)
                    messages-res $ match
                      twig-map-find entries $ TwigKey :tag |messages
                      (:none)
                        Result :ok $ assert-type ({}) (Map String Message)
                      (:some val)
                        match val
                          (:map msg-entries)
                            let
                                init $ Result :ok $ assert-type ({}) (Map String Message)
                              foldl msg-entries init $ fn (acc entry)
                                fn-type $ Fn
                                  Result (Map String Message) String
                                  , TwigEntry $ ->
                                    Result (Map String Message) String
                                match acc
                                  (:err e) (Result :err e)
                                  (:ok m)
                                    match (:key entry)
                                      (:string k)
                                        match (:val entry)
                                          (:map fields)
                                            let
                                                mid $ match
                                                  twig-map-find fields $ TwigKey :tag |id
                                                  (:some fv)
                                                    match fv
                                                      (:string s) (Result :ok s)
                                                      _ $ Result :err "|Message :id must be string"
                                                  (:none) (Result :err "|Message missing :id")
                                                mtext $ match
                                                  twig-map-find fields $ TwigKey :tag |text
                                                  (:some fv)
                                                    match fv
                                                      (:string s) (Result :ok s)
                                                      _ $ Result :err "|Message :text must be string"
                                                  (:none) (Result :err "|Message missing :text")
                                              match mid
                                                (:err e) (Result :err e)
                                                (:ok id-val)
                                                  match mtext
                                                    (:err e) (Result :err e)
                                                    (:ok text-val)
                                                      Result :ok $ .assoc m k $ Message :id id-val :text text-val
                                          _ $ Result :err "|Message entry must be map"
                                      _ $ Result :err "|Message key must be string"
                          _ $ Result :err "|Session :messages must be map"
                  match user-id-res
                    (:err e) (Result :err e)
                    (:ok user-id)
                      match id-res
                        (:err e) (Result :err e)
                        (:ok id)
                          match nickname-res
                            (:err e) (Result :err e)
                            (:ok nickname)
                              match router-res
                                (:err e) (Result :err e)
                                (:ok r)
                                  match messages-res
                                    (:err e) (Result :err e)
                                    (:ok msgs)
                                      Result :ok $ Session :user-id user-id :id id :nickname nickname :router r :messages msgs
              _ $ Result :err "|Session must be a map"
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result Session String
        'user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def user
            {} (:name None) (:id None) (:nickname None) (:avatar None) (:password None)
          :examples $ []
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
          :require $ recollect.edn-diff :refer $ TwigVal TwigKey TwigEntry TwigChange diff-twig-val try-patch-twig-val twig-patch-error-message twig-entry-tag twig-entry-str twig-map-find twig-opt-str edn->twig-val
    'app.server $ %{} 'FileEntry
      :defs $ {}
        '*client-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *client-caches ({})
          :examples $ []
          :schema $ quote $ Ref (Map Number TwigVal)
        '*initial-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *initial-db
            if
              path-exists? $ dbg storage-file
              do (println "|Found local EDN data")
                match
                  schema/parse-database $ read-file storage-file
                  (:ok db) db
                  (:err detail)
                    raise $ str "|Invalid stored database: " detail
              do (println "|Found no data") schema/database
          :examples $ []
          :schema $ quote $ Ref schema/Db
        '*reader-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reader-reel @*reel
          :examples $ []
          :schema $ quote $ Ref (ReelState schema/Db)
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel
            ReelState :base @*initial-db :db @*initial-db :records ([]) :merged? false
          :examples $ []
          :schema $ quote $ Ref (ReelState schema/Db)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op sid)
            let
                op-id $ generate-id!
                op-time $ get-timestamp $ get-time!
              if config/dev? $ println |Dispatch! op sid
              match op
                (:effect/persist) (persist-db!)
                _ $ reset! *reel $ reel-reducer @*reel updater op sid op-id op-time config/dev?
              , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op Number (-> Unit) (:features :io :state)
        'get-backup-path! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-backup-path! ()
            let
                now $ extract-time $ get-time!
              join-path $ [] calcit-dirname |backups
                str $ .unwrap $ get now :month
                str
                  .unwrap $ get now :day
                  , |-snapshot.cirru
          :examples $ []
          :schema $ quote $ Fn (-> String)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            let
                port $ match (get-env |port)
                  (:none) (:port config/site)
                  (:some text)
                    match (parse-float text)
                      (:ok value) value
                      (:err _)
                        raise $ str "|Invalid port: " text
              identity @*reader-reel
              run-server! port
              println $ str "|Server started on port:" port
            set-interval! 200 render-loop!
            set-interval! 600000 persist-db!
            on-control-c on-exit!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'on-exit! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-exit! () (persist-db!) (; println "|exit code is...") (quit! 0)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'persist-db! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-db! ()
            let
                file-content $ format-cirru-edn $ struct-with (:db @*reel)
                  :sessions $ {}
                storage-path storage-file
                backup-path $ get-backup-path!
              check-write-file! storage-path file-content
              check-write-file! backup-path file-content
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println "|Code updated..")
            if (not config/dev?) (raise "|reloading only happens in dev mode")
            reset! *reel $ refresh-reel @*reel @*initial-db replay-updater
            render-loop!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-loop! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-loop! ()
            let
                reel @*reel
              when
                not $ identical? @*reader-reel reel
                when (sync-clients! reel) (reset! *reader-reel reel)
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'replay-updater $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn replay-updater (db op sid op-id op-time)
            let
                op-text $ match op
                  (:string s) s
                  _ $ edn:format op
                decoded-op $ match (try-parse-cirru-edn-as op-text app.schema/Op)
                  (:ok v) v
                  (:err detail) (raise detail)
                decoded-sid $ match sid
                  (:number n) n
                  _ $ raise "|Expected numeric session id in reel record"
                decoded-op-id $ match op-id
                  (:string s) s
                  _ $ raise "|Expected string op id in reel record"
                decoded-op-time $ match op-time
                  (:number n) n
                  _ $ raise "|Expected numeric op time in reel record"
              updater db decoded-op decoded-sid decoded-op-id decoded-op-time
          :examples $ []
          :schema $ quote $ Fn schema/Db EdnValue EdnValue EdnValue EdnValue (-> schema/Db) (:features :io)
          :tests $ [] $ %{} 'TestEntry (:name |replays-concrete-operation-history)
            :code $ quote $ let
                reel $ ReelState :base schema/database :db schema/database :records ([]) :merged? false
                recorded $ reel-reducer reel updater (schema/Op :session/connect) 2 |c2 0 true
                replayed $ refresh-reel recorded schema/database replay-updater
              assert= (:db recorded) (:db replayed)
              assert= (:records recorded) (:records replayed)
            :tags $ #{} :server
        'run-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-server! (port)
            wss-serve!
              {} $ :port port
              fn (event)
                fn-type $ Fn wss.core/WssEvent $ -> Unit
                match event
                  (:connect sid)
                    do
                      dispatch! (schema/Op :session/connect) sid
                      println "|New client."
                  (:message sid text)
                    match (schema/parse-client-packet text)
                      (:err detail) (println "|Rejected client packet:" detail)
                      (:ok packet)
                        match packet $
                          :op op
                          dispatch! op sid
                  (:disconnect sid)
                    do (println "|Client closed!")
                      dispatch! (schema/Op :session/disconnect) sid
                  (:blob sid _) (println "|Ignoring binary client packet:" sid)
                , &unit
          :examples $ []
          :schema $ quote $ Fn Number (-> FfiTask) (:features :io :state)
        'storage-file $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def storage-file
            if (empty? calcit-dirname)
              str calcit-dirname $ :storage-file config/site
              str calcit-dirname |/ $ :storage-file config/site
          :examples $ []
          :schema $ quote String
        'sync-clients! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sync-clients! (reel)
            let
                db $ :db reel
                complete? $ ref true
              wss-each! $ fn (sid)
                fn-type $ Fn Number $ -> Unit
                match
                  get (:sessions db) sid
                  (:none) &unit
                  (:some session)
                    let
                        old-twig $ get @*client-caches sid
                        new-twig $ schema/client-store->twig-val $ twig-container db session
                          .len $ :records reel
                        changes $ match old-twig
                          (:some value) (diff-twig-val value new-twig)
                          (:none)
                            diff-twig-val (TwigVal :nil) new-twig
                      when
                        not $ empty? changes
                        match
                          wss-send! sid $ format-cirru-edn $ {} (:kind :patch) (:data changes)
                          (:accepted)
                            swap! *client-caches
                              fn (current key value) (.assoc current key value)
                              , sid new-twig
                          _ $ do (reset! complete? false) (println "|Client patch was not accepted:" sid)
                      , &unit
                , &unit
              , @complete?
          :examples $ []
          :schema $ quote $ Fn (ReelState schema/Db) (-> Bool) (:features :io :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.server
          :require (app.schema :as schema)
            app.updater :refer $ updater
            cumulo-reel.core :refer $ reel-reducer refresh-reel ReelState
            app.config :as config
            app.twig.container :refer $ twig-container
            recollect.edn-diff :refer $ TwigVal diff-twig-val
            wss.core :refer $ wss-serve! wss-send! wss-each!
            app.$meta :refer $ calcit-dirname
            calcit.std.fs :refer $ path-exists? check-write-file!
            calcit.std.time :refer $ set-interval!
            calcit.std.date :refer $ get-time! get-timestamp extract-time
            calcit.std.path :refer $ join-path
    'app.twig.container $ %{} 'FileEntry
      :defs $ {}
        'twig-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-container (db session record-count)
            let
                logged-in? $ .some? $ :user-id session
                members $ twig-members (:sessions db) (:users db)
              schema/ClientStore :logged-in? logged-in? :session session :user
                match (:user-id session)
                  (:none) None
                  (:some id)
                    .map
                      get (:users db) id
                      , twig-user
                , :router
                  struct-with (:router session)
                    :data $ if logged-in?
                      match
                        :name $ :router session
                        :home None
                        :profile $ Some $ TwigVal :map
                          -> members (.keys) (.to-list)
                            .map $ fn (sid)
                              fn-type $ Fn Number $ -> TwigEntry
                              twig-entry-num sid $ twig-opt-str $ .unwrap (get members sid)
                        _ $ Some $ TwigVal :map ([])
                      , None
                  , :count
                    .len $ :sessions db
                    , :color
                      rand-int (Some 0xffffff) None
                      , :reel-length record-count :points $ :points db
          :examples $ []
          :schema $ quote $ Fn schema/Db schema/Session Number (-> schema/ClientStore)
          :tests $ [] $ %{} 'TestEntry (:name |publishes-account-without-password)
            :code $ quote $ let
                db $ app.updater/updater
                  app.updater/updater schema/database (schema/Op :session/connect) 1 |c1 0
                  schema/Op :user/sign-up |demo |pw
                  , 1 |u1 0
                session $ .unwrap $ get (:sessions db) 1
                store $ twig-container db session 0
                user $ .unwrap $ :user store
              assert= true $ :logged-in? store
              assert= |demo $ :name user
              assert= false $ contains? (.to-map user) :password
              assert=
                {} $ 1 $ Some |demo
                twig-members (:sessions db) (:users db)
              assert= None $ :data $ :router store
            :tags $ #{} :server
        'twig-members $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-members (sessions users)
            filter-map-kv sessions $ fn (sid session)
              fn-type $ Fn Number schema/Session $ ->
                MapEntryDecision Number $ Option String
              MapEntryDecision :keep sid $ match (:user-id session)
                (:none) None
                (:some id)
                  .map (get users id)
                    fn (user)
                      fn-type $ Fn schema/User $ -> String
                      :name user
          :examples $ []
          :schema $ quote $ Fn (Map Number schema/Session) (Map String schema/User)
            -> $ Map Number $ Option String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.container
          :require
            app.twig.user :refer $ twig-user
            calcit.std.rand :refer $ rand-int
            app.schema :as schema
            recollect.edn-diff :refer $ TwigVal TwigEntry twig-entry-num twig-opt-str
    'app.twig.user $ %{} 'FileEntry
      :defs $ {} $ 'twig-user
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-user (user)
            schema/ClientUser :name (:name user) :id (:id user) :nickname (:nickname user) :avatar $ :avatar user
          :examples $ []
          :schema $ quote $ Fn schema/User (-> schema/ClientUser)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.user
          :require $ app.schema :as schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (db op sid op-id op-time)
            match op
              (:session/connect) (session/connect db &unit sid op-id op-time)
              (:session/disconnect) (session/disconnect db &unit sid op-id op-time)
              (:session/remove-message id) (session/remove-message db id sid op-id op-time)
              (:user/log-in name password)
                user/log-in db ([] name password) sid op-id op-time
              (:user/sign-up name password)
                user/sign-up db ([] name password) sid op-id op-time
              (:user/log-out) (user/log-out db &unit sid op-id op-time)
              (:router/change route) (router/change db route sid op-id op-time)
              (:workspace/add-point) (workspace/add-point db &unit sid op-id op-time)
              (:workspace/update-point key point) (workspace/update-point db key point)
              _ db
          :examples $ []
          :schema $ quote $ Fn app.schema/Db app.schema/Op Number String Number (-> app.schema/Db)
          :tests $ [] $ %{} 'TestEntry (:name |typed-account-session-lifecycle)
            :code $ quote $ let
                connected $ updater app.schema/database (app.schema/Op :session/connect) 1 |c1 10
                signed-up $ updater connected (app.schema/Op :user/sign-up |demo |pw) 1 |u1 10
                signed-out $ updater signed-up (app.schema/Op :user/log-out) 1 |o1 10
                wrong-password $ updater signed-out (app.schema/Op :user/log-in |demo |bad) 1 |w1 10
                missing-user $ updater signed-out (app.schema/Op :user/log-in |missing |pw) 1 |m1 10
                signed-in $ updater signed-out (app.schema/Op :user/log-in |demo |pw) 1 |i1 10
                duplicate $ updater signed-up (app.schema/Op :user/sign-up |demo |other) 1 |d1 10
                routed $ updater signed-in
                  app.schema/Op :router/change $ struct-with app.schema/router $ :name :profile
                  , 1 |r1 10
                message-removed $ updater wrong-password (app.schema/Op :session/remove-message |w1) 1 |r2 10
                disconnected $ updater routed (app.schema/Op :session/disconnect) 1 |x1 10
              assert= (Some 1)
                :id $ .unwrap $ get (:sessions connected) 1
              assert= (Some |u1)
                :user-id $ .unwrap $ get (:sessions signed-up) 1
              assert= |demo $ :name $ .unwrap
                get (:users signed-up) |u1
              assert= (calcit.std.hash/md5 |pw)
                :password $ .unwrap $ get (:users signed-up) |u1
              assert= None $ :avatar $ .unwrap
                get (:users signed-up) |u1
              assert= None $ :user-id $ .unwrap
                get (:sessions signed-out) 1
              assert= None $ :user-id $ .unwrap
                get (:sessions wrong-password) 1
              assert= "|Wrong password for demo" $ :text $ .unwrap
                get
                  :messages $ .unwrap $ get (:sessions wrong-password) 1
                  , |w1
              assert= "|No user named: missing" $ :text $ .unwrap
                get
                  :messages $ .unwrap $ get (:sessions missing-user) 1
                  , |m1
              assert= (Some |u1)
                :user-id $ .unwrap $ get (:sessions signed-in) 1
              assert= 1 $ .len $ :users duplicate
              assert= "|Name is taken: demo" $ :text $ .unwrap
                get
                  :messages $ .unwrap $ get (:sessions duplicate) 1
                  , |d1
              assert= :profile $ :name $ :router
                .unwrap $ get (:sessions routed) 1
              assert= 0 $ .len $ :messages
                .unwrap $ get (:sessions message-removed) 1
              assert= 0 $ .len $ :sessions disconnected
              assert= 1 $ .len $ :users disconnected
            :tags $ #{} :server
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (app.updater.session :as session) (app.updater.user :as user) (app.updater.router :as router) (app.updater.workspace :as workspace)
    'app.updater.router $ %{} 'FileEntry
      :defs $ {} $ 'change
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn change (db op-data sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some session)
                struct-with db $ :sessions $ .assoc (:sessions db) sid
                  struct-with session $ :router op-data
          :examples $ []
          :schema $ quote $ Fn app.schema/Db app.schema/Router Number String Number (-> app.schema/Db)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.router
    'app.updater.session $ %{} 'FileEntry
      :defs $ {}
        'connect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect (db op-data sid op-id op-time)
            struct-with db $ :sessions $ .assoc (:sessions db) sid
              struct-with schema/session $ :id $ Some sid
          :examples $ []
          :schema $ quote $ Fn schema/Db Unit Number String Number (-> schema/Db)
        'disconnect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn disconnect (db op-data sid op-id op-time)
            struct-with db $ :sessions $ .dissoc (:sessions db) sid
          :examples $ []
          :schema $ quote $ Fn schema/Db Unit Number String Number (-> schema/Db)
        'remove-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-message (db op-data sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some session)
                struct-with db $ :sessions $ .assoc (:sessions db) sid
                  struct-with session $ :messages $ .dissoc (:messages session) op-data
          :examples $ []
          :schema $ quote $ Fn schema/Db String Number String Number (-> schema/Db)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.session
          :require $ app.schema :as schema
    'app.updater.user $ %{} 'FileEntry
      :defs $ {}
        'log-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-in (db op-data sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some session)
                let
                    username $ .unwrap $ nth op-data 0
                    password $ .unwrap $ nth op-data 1
                  match
                    find
                      .to-list $ .distinct-values $ :users db
                      fn (user)
                        fn-type $ Fn app.schema/User $ -> Bool
                        = username $ :name user
                    (:none)
                      struct-with db $ :sessions $ .assoc (:sessions db) sid
                        struct-with session $ :messages $ .assoc (:messages session) op-id
                          app.schema/Message :id op-id :text $ str "|No user named: " username
                    (:some user)
                      if
                        = (md5 password) (:password user)
                        struct-with db $ :sessions $ .assoc (:sessions db) sid
                          struct-with session $ :user-id $ Some (:id user)
                        struct-with db $ :sessions $ .assoc (:sessions db) sid
                          struct-with session $ :messages $ .assoc (:messages session) op-id
                            app.schema/Message :id op-id :text $ str "|Wrong password for " username
          :examples $ []
          :schema $ quote $ Fn app.schema/Db (List String) Number String Number (-> app.schema/Db)
        'log-out $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-out (db op-data sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some session)
                struct-with db $ :sessions $ .assoc (:sessions db) sid
                  struct-with session $ :user-id None
          :examples $ []
          :schema $ quote $ Fn app.schema/Db Unit Number String Number (-> app.schema/Db)
        'sign-up $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sign-up (db op-data sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some session)
                let
                    username $ .unwrap $ nth op-data 0
                    password $ .unwrap $ nth op-data 1
                  if
                    .some? $ find
                      .to-list $ .distinct-values $ :users db
                      fn (user)
                        fn-type $ Fn app.schema/User $ -> Bool
                        = username $ :name user
                    struct-with db $ :sessions $ .assoc (:sessions db) sid
                      struct-with session $ :messages $ .assoc (:messages session) op-id
                        app.schema/Message :id op-id :text $ str "|Name is taken: " username
                    struct-with
                      struct-with db $ :sessions $ .assoc (:sessions db) sid
                        struct-with session $ :user-id $ Some op-id
                      :users $ .assoc (:users db) op-id $ app.schema/User :id op-id :name username :nickname (Some username) :password (md5 password) :avatar None
          :examples $ []
          :schema $ quote $ Fn app.schema/Db (List String) Number String Number (-> app.schema/Db)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.user
          :require $ calcit.std.hash :refer $ md5
    'app.updater.workspace $ %{} 'FileEntry
      :defs $ {}
        'add-point $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-point (db op-data sid op-id op-time)
            let
                points $ :points db
              struct-with db $ :points $ if (.empty? points)
                .assoc points bisection/mid-id $ [] 320 80
                assoc-append points $ []
                  + 320 $ rand-int (Some 40) None
                  + 80 $ rand-int (Some 30) None
          :examples $ []
          :schema $ quote $ Fn app.schema/Db Unit Number String Number (-> app.schema/Db)
        'update-point $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-point (db key point)
            let
                points $ :points db
              struct-with db $ :points $ if
                and
                  <
                    .unwrap $ first point
                    , 120
                  <
                    .unwrap $ last point
                    , 40
                .dissoc points key
                if
                  .some? $ get points key
                  .assoc points key point
                  , points
          :examples $ []
          :schema $ quote $ Fn app.schema/Db String (List Number) (-> app.schema/Db)
          :tests $ [] $ %{} 'TestEntry (:name |add-move-remove-points)
            :code $ quote $ let
                initial $ app.updater/updater app.schema/database (app.schema/Op :workspace/add-point) 1 |a 0
                appended $ app.updater/updater initial (app.schema/Op :workspace/add-point) 1 |b 0
                moved $ app.updater/updater initial
                  app.schema/Op :workspace/update-point bisection/mid-id $ [] 200 90
                  , 1 |c 0
                removed $ app.updater/updater moved
                  app.schema/Op :workspace/update-point bisection/mid-id $ [] 10 10
                  , 1 |d 0
                unchanged $ app.updater/updater initial
                  app.schema/Op :workspace/update-point |missing $ [] 200 90
                  , 1 |e 0
              assert= 1 $ .len $ :points initial
              assert= ([] 320 80)
                .unwrap $ get (:points initial) bisection/mid-id
              assert= 2 $ .len $ :points appended
              assert= ([] 200 90)
                .unwrap $ get (:points moved) bisection/mid-id
              assert= 0 $ .len $ :points removed
              assert= initial unchanged
            :tags $ #{} :server
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.workspace
          :require
            bisection-key.util :refer $ assoc-append
            bisection-key.core :as bisection
            calcit.std.rand :refer $ rand-int

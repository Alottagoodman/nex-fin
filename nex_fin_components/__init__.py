from __future__ import annotations

try:
    from nex_init.router import install_component_router

    _ROUTER = install_component_router(globals(), __file__, __name__, max_depth=10)
    get_interface_hashes = _ROUTER.get_interface_hashes
    __getattr__ = _ROUTER.__getattr__
    __dir__ = _ROUTER.__dir__
    __all__ = _ROUTER.all_exports
except ImportError:
    import importlib as _importlib

    _EXPORTS = {
        "DayCountConvention": ".models",
        "PriceBasis": ".models",
        "ISO4217Currency": ".models",
        "ScaleFactor": ".models",
        "FeedProvider": ".models",
        "FinancialConventionSpec": ".models",
        "PITAuditReceipt": ".models",
        "ScaleHomogeneityReceipt": ".models",
        "FeedIngressReceipt": ".models",
        "ProviderStatus": ".models",
        "OPENAI_STRICT_CONFIG": ".models",
        "year_fraction": ".convention_guard",
        "reconcile_currency_scale": ".convention_guard",
        "assert_pit_causal_order": ".convention_guard",
        "discover_available_providers": ".feed_ingress",
        "fetch_financial_feed": ".feed_ingress",
        "main": ".cli",
    }

    def __getattr__(name: str):
        if name in _EXPORTS:
            mod = _importlib.import_module(_EXPORTS[name], __name__)
            return getattr(mod, name)
        raise AttributeError(f"module {__name__!r} has no attribute {name!r}")

    def __dir__():
        return sorted(_EXPORTS.keys())

    __all__ = sorted(_EXPORTS.keys())

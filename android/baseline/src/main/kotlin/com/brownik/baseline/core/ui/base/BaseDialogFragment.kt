package com.brownik.baseline.core.ui.base

import android.app.Dialog
import android.content.DialogInterface
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.activity.ComponentDialog
import androidx.activity.addCallback
import androidx.databinding.ViewDataBinding
import androidx.fragment.app.DialogFragment
import androidx.fragment.app.Fragment

abstract class BaseDialogFragment<Binding : ViewDataBinding, Result> : DialogFragment() {

    private var _binding: Binding? = null
    protected val binding get() = _binding!!

    var resultData: Result? = null
    var dismissResult: ((result: Result?) -> Unit)? = null
    var result: ((result: Result?) -> Unit)? = null
    var cancel: () -> Unit = {}

    var windowWidth = ViewGroup.LayoutParams.WRAP_CONTENT
    var windowHeight = ViewGroup.LayoutParams.WRAP_CONTENT

    var canceledOnTouchOutside = true
    var fullScreen = false

    protected abstract fun createFragmentBinding(
        inflater: LayoutInflater,
        container: ViewGroup?
    ): Binding

    protected open fun initDataBinding() = Unit
    protected open fun initDialogFragment(savedInstanceState: Bundle?) = Unit
    protected open fun onDialogBackPressed() {
        dismiss()
    }

    override fun onCreateDialog(savedInstanceState: Bundle?): Dialog {
        val dialog = ComponentDialog(requireContext(), theme)
        dialog.onBackPressedDispatcher.addCallback(this) {
            if (canceledOnTouchOutside) onDialogBackPressed()
        }
        return dialog
    }

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View = createFragmentBinding(inflater, container).apply {
        lifecycleOwner = viewLifecycleOwner
        _binding = this
        initDataBinding()
    }.root

    override fun onStart() {
        super.onStart()
        dialog?.apply {
            isCancelable = canceledOnTouchOutside
            setCanceledOnTouchOutside(canceledOnTouchOutside)
            window?.apply {
                setLayout(windowWidth, windowHeight)
            }
        }
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)
        initDialogFragment(savedInstanceState)
    }

    override fun onDestroyView() {
        _binding = null
        super.onDestroyView()
    }

    override fun onDismiss(dialog: DialogInterface) {
        dismissResult?.invoke(resultData)
        super.onDismiss(dialog)
    }

    protected fun dismissWithAction(action: () -> Unit) {
        if (dismissResult == null) action.invoke()
        dismiss()
    }

    fun Fragment.requireBaseActivity(): BaseActivity {
        val activity = requireActivity()
        require(activity is BaseActivity)

        return activity
    }
}
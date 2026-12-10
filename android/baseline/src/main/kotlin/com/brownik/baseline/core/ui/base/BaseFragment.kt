package com.brownik.baseline.core.ui.base

import android.content.Context
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.activity.OnBackPressedCallback
import androidx.databinding.ViewDataBinding
import androidx.fragment.app.Fragment

abstract class BaseFragment<Binding : ViewDataBinding> : Fragment() {
    companion object {
        private val TAG = BaseFragment::class.java.simpleName
    }

    private var _binding: Binding? = null
    protected val binding get() = _binding!!
    protected abstract val enableBackPressed: Boolean
    private val backPressedCallback by lazy {
        object : OnBackPressedCallback(enableBackPressed) {
            override fun handleOnBackPressed() {
                onFragmentBackPressed()
            }
        }
    }

    protected open fun onFragmentBackPressed(): Unit = Unit

    protected abstract fun createBinding(
        inflater: LayoutInflater,
        container: ViewGroup?,
    ): Binding

    protected open fun initFragment(savedInstanceState: Bundle?) = Unit

    override fun onAttach(context: Context) {
        super.onAttach(context)

        requireActivity().onBackPressedDispatcher.addCallback(this, backPressedCallback)
    }

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?,
    ): View = createBinding(inflater, container).apply {
        lifecycleOwner = viewLifecycleOwner
        _binding = this
        initBinding()
    }.root

    protected open fun initBinding() = Unit

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)
        initFragment(savedInstanceState)
    }

    override fun onDestroyView() {
        _binding = null
        super.onDestroyView()
    }

    fun requireBaseActivity(): BaseActivity {
        val activity = requireActivity()
        require(activity is BaseActivity)

        return activity
    }
}